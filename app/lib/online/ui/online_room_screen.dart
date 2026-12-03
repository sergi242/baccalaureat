import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../audio/sfx.dart';
import '../../game/game_controller.dart' show GameSummary;
import '../../models/game_mode.dart';
import '../../models/round_result.dart';
import '../../nearby/lan.dart' show NearbyTechLabel, RoomServer, localAddresses;
import '../../state/profile_controller.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/radar.dart';
import '../../state/settings_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/screens/round_results_view.dart' show AnswerStatusUi;
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/answer_field.dart';
import '../../ui/widgets/countdown_ring.dart';
import '../../ui/widgets/letter_draw.dart';
import '../../ui/widgets/neon.dart';
import '../models.dart';
import '../online_session.dart';
import '../room_controller.dart';
import '../voice_chat.dart';
import '../transport.dart';
import 'account_screen.dart' show requireAccount;
import 'tournament_screens.dart' show roundName;

AnswerStatus statusOf(String s) => switch (s) {
  'unique' => AnswerStatus.unique,
  'shared' => AnswerStatus.shared,
  'wrong_letter' => AnswerStatus.wrongLetter,
  'unknown' => AnswerStatus.unknown,
  _ => AnswerStatus.empty,
};

Color teamColor(int? team) => switch (team) {
  1 => AppColors.cyan,
  2 => AppColors.pink,
  _ => AppColors.outline,
};

class OnlineRoomScreen extends StatefulWidget {
  const OnlineRoomScreen({
    super.key,
    required this.bundle,
    this.transport,
    this.nearbyHost,
  });

  final RoomBundle bundle;

  /// Nearby games pass their LAN transport; online rooms use the server.
  final RoomTransport? transport;

  /// Set when this phone hosts the nearby game: stopped on leave.
  final RoomServer? nearbyHost;

  @override
  State<OnlineRoomScreen> createState() => _OnlineRoomScreenState();
}

class _OnlineRoomScreenState extends State<OnlineRoomScreen> {
  late final RoomController room = RoomController(
    widget.transport ??
        OnlineTransport(context.read<OnlineSession>(), widget.bundle.room.code),
    widget.bundle,
  );
  late final SettingsController settings = context.read<SettingsController>();
  final Map<String, TextEditingController> _fields = {};
  final Map<String, FocusNode> _focus = {};
  StreamSubscription<(String, Map<String, dynamic>)>? _notices;
  int _fieldsRound = 0;
  String? _toast;
  Timer? _toastTimer;
  String? _flash;
  OnlinePhase? _lastPhase;
  bool _voiceAsked = false;

  @override
  void initState() {
    super.initState();
    _notices = room.notices.stream.listen(_onNotice);
    if (room.transport.isOnline) {
      final session = context.read<OnlineSession>();
      room.voice = VoiceChat(
        session: session,
        roomCode: room.state.code,
        myId: room.myId,
        peerIds: () => [
          for (final p in room.state.activePlayers)
            if (p.id != room.myId) p.id,
        ],
      );
    }
    room.addListener(_onRoom);
  }

  @override
  void dispose() {
    room.removeListener(_onRoom);
    _notices?.cancel();
    _toastTimer?.cancel();
    room.dispose();
    widget.nearbyHost?.stop();
    for (final c in _fields.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _haptic(Future<void> Function() fn) {
    if (settings.haptics) fn();
  }

  void _onRoom() {
    final phase = room.phase;
    // The game starts with several players: open the group voice chat.
    final voice = room.voice;
    if (voice != null) {
      if (voice.active) {
        voice.sync();
      } else if (!_voiceAsked &&
          context.read<OnlineSession>().hasAccount &&
          phase != OnlinePhase.lobby &&
          phase != OnlinePhase.finished &&
          room.state.activePlayers.length > 1) {
        _voiceAsked = true;
        voice.start().then((ok) {
          if (!ok && mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(context.l10n.micPermission)));
          }
        });
      }
    }
    final number = room.state.round?.number ?? 0;
    if (number != _fieldsRound) {
      _fieldsRound = number;
      for (final c in _fields.values) {
        c.clear();
      }
    }
    if (phase != _lastPhase) {
      if (phase == OnlinePhase.playing) {
        Sfx.play(Sound.start);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final first = room.state.categories.firstOrNull;
          if (first != null) _focusFor(first.id).requestFocus();
        });
      }
      if (_lastPhase == OnlinePhase.playing &&
          phase == OnlinePhase.collecting) {
        FocusManager.instance.primaryFocus?.unfocus();
        _haptic(HapticFeedback.heavyImpact);
        Sfx.play(Sound.stop);
        final by = room.state.round?.stoppedBy;
        final l = context.l10n;
        _showFlash(
          by == null
              ? l.timeUp
              : by == room.myId
              ? l.youSaidStop
              : l.saidStop(room.state.player(by)?.name ?? '?'),
        );
      }
      if (phase == OnlinePhase.finished) _record();
      _lastPhase = phase;
    }
  }

  bool _recorded = false;

  /// Online and nearby games count in the profile (stats, missions).
  void _record() {
    if (_recorded) return;
    _recorded = true;
    final ranking = room.state.ranking ?? const [];
    final me = ranking.where((r) => r.userId == room.myId).firstOrNull;
    if (me == null) return;
    Sfx.play(me.rank == 1 ? Sound.win : Sound.lose);
    final stats = room.myStats;
    context.read<ProfileController>().record(
      GameSummary(
        mode: room.transport.isOnline ? GameMode.online : GameMode.nearby,
        score: room.state.player(room.myId)?.score ?? me.score,
        rank: me.rank,
        playerCount: ranking.length,
        rounds: room.state.currentRound,
        validWords: stats.valid,
        uniqueWords: stats.unique,
        perfectRounds: stats.perfect,
        stopsFirst: stats.stops,
        survivedRounds: 0,
        fullAlphabet: room.state.fullAlphabet,
      ),
    );
  }

  void _onNotice((String, Map<String, dynamic>) n) {
    final (name, data) = n;
    final l = context.l10n;
    String? who(String key) => (data[key] as Map?)?['name'] as String?;
    switch (name) {
      case 'player.joined':
        if ((data['user'] as Map?)?['id'] != room.myId) {
          _showToast(l.playerJoined(who('user') ?? '?'));
        }
      case 'player.left':
        _showToast(l.playerLeft(who('user') ?? '?'));
      case 'chat':
        final m = data['message'] as ChatMessage;
        if (m.userId != room.myId) {
          Sfx.play(Sound.message);
          _showToast('${room.state.player(m.userId)?.name ?? '?'} : ${m.body}');
        }
    }
  }

  void _showToast(String text) {
    _toastTimer?.cancel();
    setState(() => _toast = text);
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _showFlash(String text) {
    setState(() => _flash = text);
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  TextEditingController _fieldFor(String id) =>
      _fields.putIfAbsent(id, TextEditingController.new);
  FocusNode _focusFor(String id) => _focus.putIfAbsent(id, FocusNode.new);

  Future<void> _leave() async {
    final l = context.l10n;
    final finished = room.phase == OnlinePhase.finished;
    if (!finished) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.leaveRoom),
          content: room.phase == OnlinePhase.lobby ? null : Text(l.quitBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.quit),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await room.leave();
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _act(Future<bool> Function() action) async {
    final ok = await action();
    if (!ok && mounted && room.lastError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorText(room.lastError!))));
    }
  }

  String _errorText(String code) {
    final l = context.l10n;
    return switch (code) {
      'need_two_players' => l.needTwoPlayers,
      'network' => l.onlineError,
      _ => l.errGeneric,
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: ListenableBuilder(
        listenable: room,
        builder: (context, _) => Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(child: _body()),
                if (_toast != null)
                  Positioned(
                    top: 70,
                    left: 16,
                    right: 16,
                    child: Center(child: Toast(_toast!)),
                  ),
                if (_flash != null) Positioned.fill(child: _stopFlash(_flash!)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    switch (room.phase) {
      case OnlinePhase.lobby:
        return _Lobby(
          room: room,
          onLeave: _leave,
          onAct: _act,
          visibleOn: widget.nearbyHost?.techs.map((t) => t.label).join(' + '),
        );
      case OnlinePhase.drawing:
        final r = room.state.round!;
        return Column(
          children: [
            _header(),
            Expanded(
              child: Center(
                child: LetterDraw(
                  key: ValueKey('draw${r.number}'),
                  letter: r.letter,
                  pool: const [
                    'A',
                    'B',
                    'C',
                    'D',
                    'E',
                    'F',
                    'G',
                    'L',
                    'M',
                    'P',
                    'R',
                    'S',
                    'T',
                  ],
                  haptics: settings.haptics,
                  subtitle: _roundLabel().toUpperCase(),
                  title: context.l10n.drawingLetter,
                  onDone: () {},
                ),
              ),
            ),
          ],
        );
      case OnlinePhase.playing:
      case OnlinePhase.collecting:
        return _playing();
      case OnlinePhase.review:
        return _Review(room: room, header: _header(), onAct: _act);
      case OnlinePhase.finished:
        return _Final(room: room, onLeave: _leave);
    }
  }

  String _roundLabel() {
    final l = context.l10n;
    final r = room.state.round;
    if (r == null) return '';
    final t = room.state.tournament;
    if (t == null) return l.roundOf(r.number, room.state.totalRounds);
    final name = roundName(l, t.round, t.rounds);
    return room.state.suddenDeath
        ? '$name · ${l.suddenDeath}'
        : '$name · ${l.roundOf(r.number, room.state.totalRounds)}';
  }

  Widget _header({Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.close_rounded), onPressed: _leave),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _roundLabel().toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                _PlayersStrip(room: room),
              ],
            ),
          ),
          ?trailing,
          _VoiceButton(room: room),
          _ChatButton(room: room),
        ],
      ),
    );
  }

  Widget _playing() {
    final l = context.l10n;
    final cats = room.state.categories;
    final collecting = room.phase == OnlinePhase.collecting;
    return Column(
      children: [
        _header(
          trailing: Row(
            children: [
              LetterBadge(room.state.round!.letter),
              const SizedBox(width: 10),
              CountdownRing(
                secondsLeft: room.secondsLeft,
                totalSeconds: room.roundSeconds,
                size: 54,
              ),
            ],
          ),
        ),
        Expanded(
          child: AbsorbPointer(
            absorbing: collecting,
            child: Opacity(
              opacity: collecting ? 0.5 : 1,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: cats.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => AnswerField(
                  label: cats[i].name,
                  letter: room.state.round!.letter,
                  controller: _fieldFor(cats[i].id),
                  focusNode: _focusFor(cats[i].id),
                  isLast: i == cats.length - 1,
                  onChanged: (v) => room.setAnswer(cats[i].id, v),
                  onSubmitted: () {
                    if (i < cats.length - 1) {
                      _focusFor(cats[i + 1].id).requestFocus();
                    } else if (room.canStop) {
                      _act(room.stop);
                    }
                  },
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.outline)),
          ),
          child: collecting
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        room.submitted ? l.submittedWaiting : l.waitingAnswers,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!room.canStop)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          l.fillAll,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    NeonButton(
                      label: l.stop,
                      icon: Icons.front_hand_rounded,
                      gradient: AppColors.redGradient,
                      fontSize: 22,
                      onPressed: room.canStop && !room.busy
                          ? () => _act(room.stop)
                          : null,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _stopFlash(String text) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Container(
        color: AppColors.background.withValues(alpha: 0.85 * t.clamp(0, 1)),
        alignment: Alignment.center,
        child: Transform.scale(scale: 0.5 + 0.5 * t, child: child),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GradientText(
            context.l10n.stop,
            gradient: AppColors.redGradient,
            style: const TextStyle(fontSize: 96, fontWeight: FontWeight.w900),
          ),
          Text(text, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ widgets

class _PlayersStrip extends StatelessWidget {
  const _PlayersStrip({required this.room});

  final RoomController room;

  @override
  Widget build(BuildContext context) {
    final r = room.state.round;
    return SizedBox(
      height: 30,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final p in room.state.activePlayers)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: AvatarBubble(
                p.avatar,
                size: 28,
                ring: r != null && r.submitted.contains(p.id)
                    ? AppColors.green
                    : room.state.isTeams
                    ? teamColor(p.team)
                    : p.id == room.myId
                    ? AppColors.cyan
                    : AppColors.outline,
              ),
            ),
        ],
      ),
    );
  }
}

/// Group voice chat: join, mute and unmute the microphone.
class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.room});

  final RoomController room;

  @override
  Widget build(BuildContext context) {
    final voice = room.voice;
    if (voice == null || room.state.activePlayers.length < 2) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    return ListenableBuilder(
      listenable: voice,
      builder: (context, _) {
        final IconData icon;
        final Color color;
        final String tip;
        if (!voice.active) {
          icon = Icons.headset_mic_rounded;
          color = AppColors.textMuted;
          tip = l.voiceJoin;
        } else if (voice.muted) {
          icon = Icons.mic_off_rounded;
          color = AppColors.red;
          tip = l.voiceUnmute;
        } else {
          icon = Icons.mic_rounded;
          color = AppColors.green;
          tip = l.voiceMute;
        }
        return Badge(
          isLabelVisible: voice.active && voice.connected > 0,
          label: Text('${voice.connected}'),
          backgroundColor: AppColors.green,
          child: IconButton(
            tooltip: tip,
            icon: Icon(icon, color: color),
            onPressed: () async {
              if (!voice.active) {
                // Voice chat needs a real account.
                if (!await requireAccount(context)) return;
                final ok = await voice.start();
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l.micPermission)));
                }
              } else {
                voice.setMuted(!voice.muted);
              }
            },
          ),
        );
      },
    );
  }
}

class _ChatButton extends StatelessWidget {
  const _ChatButton({required this.room});

  final RoomController room;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: room.unread > 0,
      label: Text('${room.unread}'),
      backgroundColor: AppColors.pink,
      child: IconButton(
        tooltip: context.l10n.chat,
        icon: const Icon(Icons.chat_bubble_rounded, color: AppColors.cyan),
        onPressed: () {
          room.markRead();
          showChatSheet(context, room);
        },
      ),
    );
  }
}

Future<void> showChatSheet(BuildContext context, RoomController room) {
  final controller = TextEditingController();
  final l = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.6,
        child: ListenableBuilder(
          listenable: room,
          builder: (ctx, _) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l.chat, style: Theme.of(ctx).textTheme.titleLarge),
              ),
              Expanded(
                child: room.messages.isEmpty
                    ? Center(
                        child: Text(
                          l.noMessages,
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                      )
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: room.messages.length,
                        itemBuilder: (ctx, i) {
                          final m = room.messages[room.messages.length - 1 - i];
                          final p = room.state.player(m.userId);
                          final mine = m.userId == room.myId;
                          return Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              constraints: const BoxConstraints(maxWidth: 280),
                              decoration: BoxDecoration(
                                color: mine
                                    ? AppColors.violet.withValues(alpha: 0.5)
                                    : AppColors.surfaceHigh,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!mine)
                                    Text(
                                      p?.name ?? '?',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.cyan,
                                      ),
                                    ),
                                  Text(m.body),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: TextField(
                    controller: controller,
                    maxLength: 300,
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      hintText: l.chatHint,
                      counterText: '',
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.send_rounded,
                          color: AppColors.cyan,
                        ),
                        onPressed: () {
                          room.send(controller.text);
                          controller.clear();
                        },
                      ),
                    ),
                    onSubmitted: (v) {
                      room.send(v);
                      controller.clear();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// -------------------------------------------------------------------- lobby

class _Lobby extends StatelessWidget {
  const _Lobby({
    required this.room,
    required this.onLeave,
    required this.onAct,
    this.visibleOn,
  });

  /// Nearby host: the technologies the room is visible on ("Wi-Fi + Bluetooth").
  final String? visibleOn;

  final RoomController room;
  final VoidCallback onLeave;
  final Future<void> Function(Future<bool> Function()) onAct;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = room.state;
    final nearby = !room.transport.isOnline;
    final players = [
      ...s.activePlayers.where((p) => p.id == room.myId),
      ...s.activePlayers.where((p) => p.id != room.myId),
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: onLeave,
              ),
              Expanded(
                child: Text(
                  nearby
                      ? l.duelRoom
                      : s.isPublic
                      ? l.playStrangers
                      : l.onlineGame,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 24),
                ),
              ),
              _VoiceButton(room: room),
              _ChatButton(room: room),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              if (s.tournament != null)
                GlassCard(
                  glow: AppColors.amber,
                  child: Row(
                    children: [
                      const Icon3D('trophy', size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${s.tournament!.name} · ${roundName(l, s.tournament!.round, s.tournament!.rounds)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                )
              else if (nearby)
                FutureBuilder<List<String>>(
                  future: localAddresses(),
                  builder: (context, snap) =>
                      room.isHost && (snap.data?.isNotEmpty ?? false)
                      ? GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon3D('phone', size: 32),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  [
                                    if (visibleOn != null)
                                      l.hostingOn(visibleOn!),
                                    l.yourAddress(snap.data!.first),
                                  ].join('\n'),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                )
              else if (!s.isPublic)
                GlassCard(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: s.code));
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.codeCopied)));
                  },
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Text(
                        l.roomCode,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        s.code,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.copy_rounded),
                    ],
                  ),
                )
              else
                GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l.publicAutostart)),
                    ],
                  ),
                ),
              RadarRoom(
                height: 400,
                center: l.vs,
                scanning: players.length < 2,
                players: [
                  for (final p in players)
                    RadarPlayer(
                      key: '${p.id}',
                      avatar: p.avatar,
                      name: p.id == room.myId ? l.you : p.name,
                      badge: p.id == s.hostId ? l.host : l.levelShort(p.level),
                      country: p.country,
                      frame: s.isTeams && p.team != null
                          ? teamColor(p.team)
                          : p.id == room.myId
                          ? AppColors.amber
                          : Colors.white,
                    ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill(
                    l.playersCount(players.length, s.maxPlayers),
                    color: Colors.white,
                  ),
                  Pill(
                    l.categoriesCount(s.categories.length),
                    color: AppColors.cyan,
                  ),
                  Pill(l.seconds(room.roundSeconds), color: AppColors.amber),
                  Pill(
                    s.fullAlphabet
                        ? l.fullAlphabet
                        : '${s.totalRounds} × ${l.roundsLabel}',
                    color: AppColors.pink,
                  ),
                  if (s.isTeams) Pill(l.teamMode, color: AppColors.green),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.categories.map((c) => c.name).join(' · '),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (room.transport.isOnline &&
                  !s.isPublic &&
                  s.tournament == null)
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: Text(l.invite),
                    onPressed: () => _inviteSheet(context, room),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: room.isHost && s.tournament == null
                ? NeonButton(
                    label: players.length < 2 ? l.needTwoPlayers : l.startGame,
                    icon: Icons.play_arrow_rounded,
                    onPressed: players.length >= 2 && !room.busy
                        ? () => onAct(room.start)
                        : null,
                  )
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      s.tournament != null ? l.matchWaiting : l.waitingHost,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

Future<void> _inviteSheet(BuildContext context, RoomController room) async {
  final l = context.l10n;
  final session = context.read<OnlineSession>();
  final messenger = ScaffoldMessenger.of(context);
  final data = await session.friends();
  final friends = (data['friends'] as List).cast<Map<String, dynamic>>();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: friends.isEmpty
            ? Text(l.noFriends)
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final f in friends)
                    ListTile(
                      leading: AvatarBubble(f['avatar'] as String, size: 40),
                      title: Text(f['name'] as String),
                      trailing: FilledButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          try {
                            await session.invite(
                              room.state.code,
                              f['id'] as int,
                            );
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  l.inviteSent(f['name'] as String),
                                ),
                              ),
                            );
                          } catch (_) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(l.errGeneric)),
                            );
                          }
                        },
                        child: Text(l.invite),
                      ),
                    ),
                ],
              ),
      ),
    ),
  );
}

// ------------------------------------------------------------------- review

class _Review extends StatelessWidget {
  const _Review({
    required this.room,
    required this.header,
    required this.onAct,
  });

  final RoomController room;
  final Widget header;
  final Future<void> Function(Future<bool> Function()) onAct;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = room.state;
    final results = s.results ?? const {};
    int roundPoints(int id) => (results[id]?.values ?? const <OnlineAnswer>[])
        .fold(0, (a, b) => a + b.points);
    final players = s.players.where((p) => results.containsKey(p.id)).toList()
      ..sort((a, b) => roundPoints(b.id).compareTo(roundPoints(a.id)));
    final last = s.currentRound >= s.totalRounds;

    return Column(
      children: [
        header,
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              if (s.isTeams) _TeamScores(state: s),
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    for (final (i, p) in players.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: i == 0
                                      ? AppColors.amber
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                            AvatarBubble(
                              p.avatar,
                              size: 30,
                              ring: s.isTeams
                                  ? teamColor(p.team)
                                  : p.id == room.myId
                                  ? AppColors.cyan
                                  : AppColors.outline,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                p.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: p.id == room.myId
                                      ? AppColors.cyan
                                      : null,
                                ),
                              ),
                            ),
                            if (s.round?.stoppedBy == p.id)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Icon(
                                  Icons.front_hand_rounded,
                                  size: 16,
                                  color: AppColors.red,
                                ),
                              ),
                            Text(
                              '+${roundPoints(p.id)}',
                              style: const TextStyle(
                                color: AppColors.green,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(
                              width: 56,
                              child: Text(
                                '${p.score}',
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final c in s.categories)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CategoryCard(
                    room: room,
                    category: c,
                    players: players,
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: s.tournament != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        l.nextRoundAuto(
                          (((s.round?.reviewUntil ?? room.now) - room.now) /
                                  1000)
                              .ceil()
                              .clamp(0, 99),
                        ),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                : room.isHost
                ? NeonButton(
                    label: last ? l.seeResults : l.nextRound,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: room.busy ? null : () => onAct(room.next),
                  )
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l.waitingHost,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _TeamScores extends StatelessWidget {
  const _TeamScores({required this.state});

  final RoomState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (final e in state.teamScores.entries) ...[
            Expanded(
              child: GlassCard(
                glow: teamColor(e.key),
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      context.l10n.teamN(e.key),
                      style: TextStyle(
                        color: teamColor(e.key),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${e.value}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (e.key != state.teamScores.keys.last) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.room,
    required this.category,
    required this.players,
  });

  final RoomController room;
  final OnlineCategory category;
  final List<RoomPlayerView> players;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final results = room.state.results ?? const {};
    final mine = results[room.myId]?[category.id];
    final others = players.where((p) => p.id != room.myId).toList();
    final status = statusOf(mine?.status ?? 'empty');

    return GlassCard(
      padding: const EdgeInsets.all(14),
      glow: status.color.withValues(alpha: 0.6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category.name,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Pill(status.label(l), color: status.color),
              const SizedBox(width: 8),
              Text(
                '+${mine?.points ?? 0}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: (mine?.points ?? 0) > 0
                      ? AppColors.green
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            (mine?.value ?? '').isEmpty ? '—' : mine!.value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              decoration: status == AnswerStatus.wrongLetter
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
          if (mine?.corrected != null)
            Text(
              l.correctedTo(mine!.corrected!),
              style: const TextStyle(color: AppColors.amber, fontSize: 13),
            ),
          if (mine != null) _contestLine(context, mine, own: true),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final p in others)
              if (results[p.id]?[category.id] case final a?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AvatarBubble(p.avatar, size: 24),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              a.value.isEmpty ? '—' : a.value,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: a.value.isEmpty
                                    ? AppColors.textMuted
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            a.points > 0
                                ? '+${a.points}'
                                : statusOf(a.status).label(l),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: statusOf(a.status).color,
                            ),
                          ),
                        ],
                      ),
                      _contestLine(context, a, own: false),
                    ],
                  ),
                ),
          ],
        ],
      ),
    );
  }

  Widget _contestLine(
    BuildContext context,
    OnlineAnswer a, {
    required bool own,
  }) {
    final l = context.l10n;
    switch (a.contest) {
      case null:
        if (own && a.status == 'unknown' && room.state.tournament == null) {
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.cyan,
                side: const BorderSide(color: AppColors.cyan),
              ),
              icon: const Icon(Icons.gavel_rounded, size: 18),
              label: Text(l.contest),
              onPressed: () => room.contest(a.id),
            ),
          );
        }
        return const SizedBox.shrink();
      case 'accepted':
        return Text(
          l.contested,
          style: const TextStyle(color: AppColors.cyan, fontSize: 13),
        );
      case 'rejected':
        return Text(
          l.contestRejected,
          style: const TextStyle(color: AppColors.red, fontSize: 13),
        );
      default: // open
        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Pill(l.contestOpen, color: AppColors.cyan),
                  const SizedBox(width: 10),
                  Text(
                    l.votes(a.yes, a.no),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              if (!own)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.green.withValues(
                              alpha: 0.25,
                            ),
                            foregroundColor: AppColors.green,
                          ),
                          icon: const Icon(Icons.thumb_up_rounded, size: 18),
                          onPressed: () => room.vote(a.id, true),
                          label: Text(l.accept),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.red.withValues(
                              alpha: 0.2,
                            ),
                            foregroundColor: AppColors.red,
                          ),
                          icon: const Icon(Icons.thumb_down_rounded, size: 18),
                          onPressed: () => room.vote(a.id, false),
                          label: Text(l.reject),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
    }
  }
}

// -------------------------------------------------------------------- final

class _Final extends StatelessWidget {
  const _Final({required this.room, required this.onLeave});

  final RoomController room;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = room.state;
    final ranking = s.ranking ?? const [];
    final me = ranking.where((r) => r.userId == room.myId).firstOrNull;
    final won = me?.rank == 1;
    final winnerTeam = s.isTeams && ranking.isNotEmpty
        ? ranking.first.team
        : null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
            children: [
              Center(child: Icon3D(won ? 'trophy' : 'star', size: 96)),
              Center(
                child: GradientText(
                  won ? l.victory : l.gameOver,
                  gradient: won
                      ? AppColors.warmGradient
                      : AppColors.primaryGradient,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (winnerTeam != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Pill(
                      l.teamWins(winnerTeam),
                      color: teamColor(winnerTeam),
                    ),
                  ),
                ),
              if (me != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l.rankLabel(me.rank, ranking.length),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              for (final r in ranking)
                if (s.player(r.userId) case final p?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      glow: r.rank == 1
                          ? AppColors.amber
                          : (s.isTeams ? teamColor(p.team) : null),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Medal(r.rank, size: 30),
                          ),
                          AvatarBubble(
                            p.avatar,
                            size: 36,
                            ring: p.id == room.myId
                                ? AppColors.cyan
                                : AppColors.outline,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: NameWithFlag(
                              p.name,
                              p.country,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: p.id == room.myId
                                    ? AppColors.cyan
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            s.isTeams
                                ? '${p.score} (${r.score})'
                                : '${p.score}',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: NeonButton(
              label: room.state.tournament != null
                  ? l.backToBracket
                  : l.backHome,
              icon: room.state.tournament != null
                  ? Icons.account_tree_rounded
                  : Icons.home_rounded,
              onPressed: () {
                if (room.transport.isOnline) {
                  context.read<OnlineSession>().refreshMe();
                }
                onLeave();
              },
            ),
          ),
        ),
      ],
    );
  }
}
