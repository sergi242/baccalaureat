import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../../audio/sfx.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/neon.dart';
import '../../ui/widgets/states.dart';
import '../direct_messages.dart';
import '../models.dart';
import '../online_session.dart';

/// Private conversation with a friend: text and voice notes.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.user});

  final OnlineUser user;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final OnlineSession session = context.read<OnlineSession>();
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final _voiceCache = <int, Uint8List>{};
  List<DirectMessage> _messages = [];
  StreamSubscription<(DirectMessage, OnlineUser)>? _sub;
  StreamSubscription<void>? _playerDone;
  bool _loading = true;
  bool _error = false;
  bool _sending = false;
  bool _recording = false;
  int _seconds = 0;
  Timer? _recordTimer;
  int? _playingId;
  int? _loadingVoiceId;

  @override
  void initState() {
    super.initState();
    session.openChatWith = widget.user.id;
    _sub = session.directMessages.listen((e) {
      final (m, from) = e;
      if (from.id != widget.user.id || !mounted) return;
      Sfx.play(Sound.message);
      setState(() => _messages = [..._messages, m]);
      session.thread(widget.user.id); // mark as read
      _toBottom();
    });
    _playerDone = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingId = null);
    });
    _load();
  }

  @override
  void dispose() {
    session.openChatWith = null;
    _sub?.cancel();
    _playerDone?.cancel();
    _recordTimer?.cancel();
    _recorder.dispose();
    _player.dispose();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final list = await session.thread(widget.user.id);
      if (!mounted) return;
      setState(() {
        _messages = list;
        _loading = false;
      });
      _toBottom();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    }
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _failed() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.sendFailed)));
  }

  Future<void> _sendText() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final m = await session.sendText(widget.user.id, body);
      _text.clear();
      Sfx.play(Sound.pop);
      if (mounted) setState(() => _messages = [..._messages, m]);
      _toBottom();
    } catch (_) {
      _failed();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // ------------------------------------------------------------- voice

  Future<void> _startRecording() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (kIsWeb) {
      messenger.showSnackBar(SnackBar(content: Text(l.voiceUnavailable)));
      return;
    }
    try {
      if (!await _recorder.hasPermission()) {
        messenger.showSnackBar(SnackBar(content: Text(l.micPermission)));
        return;
      }
      final dir = await getTemporaryDirectory();
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 48000),
        path: '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      Sfx.play(Sound.record);
      HapticFeedback.mediumImpact();
      setState(() {
        _recording = true;
        _seconds = 0;
      });
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _seconds++);
        if (_seconds >= 60) _finishRecording(send: true);
      });
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.voiceUnavailable)));
    }
  }

  Future<void> _finishRecording({required bool send}) async {
    if (!_recording) return;
    _recordTimer?.cancel();
    final seconds = _seconds.clamp(1, 60);
    setState(() => _recording = false);
    String? path;
    try {
      path = await _recorder.stop();
    } catch (_) {}
    if (path == null) return;
    final file = File(path);
    try {
      if (!send || _seconds < 1) return;
      final bytes = await file.readAsBytes();
      setState(() => _sending = true);
      final m = await session.sendVoice(widget.user.id, bytes, seconds);
      _voiceCache[m.id] = bytes;
      Sfx.play(Sound.pop);
      if (mounted) setState(() => _messages = [..._messages, m]);
      _toBottom();
    } catch (_) {
      _failed();
    } finally {
      if (mounted) setState(() => _sending = false);
      try {
        await file.delete();
      } catch (_) {}
    }
  }

  Future<void> _togglePlay(DirectMessage m) async {
    if (_playingId == m.id) {
      await _player.stop();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    try {
      var bytes = _voiceCache[m.id];
      if (bytes == null) {
        setState(() => _loadingVoiceId = m.id);
        bytes = await session.voiceBytes(m.id);
        _voiceCache[m.id] = bytes;
      }
      if (!mounted) return;
      setState(() {
        _loadingVoiceId = null;
        _playingId = m.id;
      });
      await _player.stop();
      await _player.play(BytesSource(bytes, mimeType: 'audio/mp4'));
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingVoiceId = null;
          _playingId = null;
        });
      }
      _failed();
    }
  }

  // ---------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hasText = _text.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            AvatarBubble(widget.user.avatar, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _body(l)),
            _inputBar(l, hasText),
          ],
        ),
      ),
    );
  }

  Widget _body(dynamic l) {
    if (_loading) return LoadingView(message: l.loading);
    if (_error) {
      return EmptyState(
        icon: 'globe',
        title: l.onlineError,
        actionLabel: l.retry,
        onAction: _load,
      );
    }
    if (_messages.isEmpty) {
      return EmptyState(icon: 'heart', title: l.noMessagesYet);
    }
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      itemCount: _messages.length,
      itemBuilder: (context, i) {
        final m = _messages[_messages.length - 1 - i];
        return _Bubble(
          message: m,
          mine: m.senderId == session.me?.id,
          playing: _playingId == m.id,
          loadingVoice: _loadingVoiceId == m.id,
          onPlay: () => _togglePlay(m),
        );
      },
    );
  }

  Widget _inputBar(dynamic l, bool hasText) {
    if (_recording) {
      return Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        color: AppColors.panel,
        child: Row(
          children: [
            IconButton(
              tooltip: l.cancel,
              iconSize: 30,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.red,
              ),
              onPressed: () => _finishRecording(send: false),
            ),
            const Icon(Icons.fiber_manual_record, color: AppColors.red),
            const SizedBox(width: 6),
            Text(
              '${l.recordingTitle} ${_fmt(_seconds)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            _RoundButton(
              icon: Icons.send_rounded,
              tooltip: l.voiceMessage,
              onTap: () => _finishRecording(send: true),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      color: AppColors.panel,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _text,
              minLines: 1,
              maxLines: 4,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.typeMessage,
                counterText: '',
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          hasText
              ? _RoundButton(
                  icon: Icons.send_rounded,
                  tooltip: l.send,
                  onTap: _sending ? null : _sendText,
                )
              : _RoundButton(
                  icon: Icons.mic_rounded,
                  tooltip: l.voiceMessage,
                  onTap: _sending ? null : _startRecording,
                ),
        ],
      ),
    );
  }
}

String _fmt(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.playing,
    required this.loadingVoice,
    required this.onPlay,
  });

  final DirectMessage message;
  final bool mine;
  final bool playing;
  final bool loadingVoice;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = message.at == null
        ? ''
        : DateFormat.Hm(locale).format(message.at!);
    final fg = mine ? AppColors.bgBottom : Colors.white;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        decoration: BoxDecoration(
          color: mine ? Colors.white : Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.hasAudio)
              _VoiceRow(
                seconds: message.audioSeconds ?? 1,
                playing: playing,
                loading: loadingVoice,
                color: fg,
                onTap: onPlay,
              ),
            if (message.body != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  message.body!,
                  style: TextStyle(fontSize: 17, color: fg),
                ),
              ),
            const SizedBox(height: 2),
            Text(
              time,
              style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.seconds,
    required this.playing,
    required this.loading,
    required this.color,
    required this.onTap,
  });

  final int seconds;
  final bool playing;
  final bool loading;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: loading
                ? Padding(
                    padding: const EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: color,
                    ),
                  )
                : Icon(
                    playing
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded,
                    size: 44,
                    color: AppColors.pink,
                  ),
          ),
          const SizedBox(width: 8),
          // A fixed waveform look, not the real signal.
          for (final h in const [10.0, 18.0, 12.0, 22.0, 14.0, 20.0, 9.0, 16.0])
            Container(
              width: 3,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: playing ? 1 : 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          const SizedBox(width: 8),
          Text(
            _fmt(seconds),
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}
