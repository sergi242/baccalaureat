import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../audio/sfx.dart';
import '../../data/dictionary.dart';
import '../../game/game_controller.dart';
import '../../models/game_mode.dart';
import '../../models/player.dart';
import '../../state/profile_controller.dart';
import '../../state/settings_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/answer_field.dart';
import '../widgets/countdown_ring.dart';
import '../widgets/letter_draw.dart';
import '../widgets/neon.dart';
import 'final_screen.dart';
import 'round_results_view.dart';

String categoryName(Dictionary dictionary, String id) =>
    dictionary.nameOf(id) ??
    (id.startsWith('custom:') ? id.substring('custom:'.length) : id);

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.config, required this.dictionary});

  final GameConfig config;
  final Dictionary dictionary;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController game;
  late final SettingsController settings = context.read<SettingsController>();
  final Map<String, TextEditingController> _fields = {};
  final Map<String, FocusNode> _focus = {};
  GamePhase _lastPhase = GamePhase.letterDraw;
  final Set<String> _announced = {};
  String? _toast;
  Timer? _toastTimer;
  bool _showStopFlash = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileController>();
    game = GameController(
      config: widget.config,
      dictionary: widget.dictionary,
      humanName: profile.pseudo,
      humanAvatar: profile.avatar,
      onLearn: (cat, word) =>
          settings.learn(widget.dictionary.language, cat, word),
    );
    for (final c in widget.config.categoryIds) {
      _fields[c] = TextEditingController();
      _focus[c] = FocusNode();
    }
    game.addListener(_onGameChanged);
    game.drawLetter();
  }

  @override
  void dispose() {
    game.removeListener(_onGameChanged);
    game.dispose();
    _toastTimer?.cancel();
    for (final f in _fields.values) {
      f.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _haptic(Future<void> Function() fn) {
    if (settings.haptics) fn();
  }

  void _onGameChanged() {
    // A bot finished writing: small toast.
    if (game.phase == GamePhase.playing) {
      final fresh = game.finishedBots.difference(_announced);
      if (fresh.isNotEmpty) {
        _announced.addAll(fresh);
        _showToast(
          context.l10n.botFinished(playerById(game, fresh.first).name),
        );
        _haptic(HapticFeedback.lightImpact);
      }
    }

    if (game.phase == GamePhase.playing &&
        game.secondsLeft <= 5 &&
        game.secondsLeft > 0) {
      _haptic(HapticFeedback.selectionClick);
      Sfx.play(Sound.tick);
    }

    if (game.phase != _lastPhase) {
      final previous = _lastPhase;
      _lastPhase = game.phase;
      if (game.phase == GamePhase.playing) {
        Sfx.play(Sound.start);
        for (final f in _fields.values) {
          f.clear();
        }
        _announced.clear();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _focus[widget.config.categoryIds.first]?.requestFocus();
        });
      }
      if (game.phase == GamePhase.roundOver && previous == GamePhase.playing) {
        FocusManager.instance.primaryFocus?.unfocus();
        _haptic(HapticFeedback.heavyImpact);
        Sfx.play(Sound.stop);
        setState(() => _showStopFlash = true);
        Timer(const Duration(milliseconds: 1400), () {
          if (mounted) setState(() => _showStopFlash = false);
        });
      }
      if (game.phase == GamePhase.gameOver) _finish();
    }
  }

  void _showToast(String text) {
    _toastTimer?.cancel();
    setState(() => _toast = text);
    _toastTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _finish() {
    final summary = game.summary();
    final (xp, trophies) = context.read<ProfileController>().record(summary);
    Sfx.play(summary.won ? Sound.win : Sound.lose);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => FinalScreen(
          game: game,
          summary: summary,
          xpGained: xp,
          newTrophies: trophies,
        ),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  Future<bool> _confirmQuit() async {
    final l = context.l10n;
    final quit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.quitTitle),
        content: Text(l.quitBody),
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
    return quit ?? false;
  }

  String _roundLabel() {
    final l = context.l10n;
    return switch (widget.config.mode) {
      GameMode.classic ||
      GameMode.duel => l.roundOf(game.roundNumber, widget.config.rounds),
      _ => l.roundN(game.roundNumber),
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmQuit() && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: ListenableBuilder(
        listenable: game,
        builder: (context, _) => Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(child: _body()),
                if (_toast != null)
                  Positioned(
                    top: 86,
                    left: 0,
                    right: 0,
                    child: Center(child: Toast(_toast!)),
                  ),
                if (_showStopFlash) Positioned.fill(child: _stopFlash()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    switch (game.phase) {
      case GamePhase.letterDraw:
        return Center(
          child: LetterDraw(
            key: ValueKey('draw${game.roundNumber}'),
            letter: game.letter,
            pool: widget.config.letters,
            haptics: settings.haptics,
            subtitle: _roundLabel().toUpperCase(),
            title: context.l10n.drawingLetter,
            onDone: game.beginRound,
          ),
        );
      case GamePhase.playing:
        return _playing();
      case GamePhase.roundOver:
      case GamePhase.gameOver:
        return RoundResultsView(
          game: game,
          roundLabel: _roundLabel(),
          onContinue: game.continueGame,
          onQuit: () async {
            if (await _confirmQuit() && mounted) Navigator.of(context).pop();
          },
        );
    }
  }

  Widget _playing() {
    final l = context.l10n;
    final ids = widget.config.categoryIds;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () async {
                  if (await _confirmQuit() && mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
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
                    _opponents(),
                  ],
                ),
              ),
              LetterBadge(game.letter),
              const SizedBox(width: 12),
              CountdownRing(
                secondsLeft: game.secondsLeft,
                totalSeconds: game.roundSeconds,
                size: 58,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: ids.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => AnswerField(
              label: categoryName(widget.dictionary, ids[i]),
              letter: game.letter,
              controller: _fields[ids[i]]!,
              focusNode: _focus[ids[i]]!,
              isLast: i == ids.length - 1,
              onChanged: (v) => game.setAnswer(ids[i], v),
              onSubmitted: () {
                if (i < ids.length - 1) {
                  _focus[ids[i + 1]]!.requestFocus();
                } else if (game.canStop) {
                  game.stop();
                }
              },
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.outline)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!game.canStop)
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
                onPressed: game.canStop ? game.stop : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _opponents() {
    final bots = game.activePlayers.where((p) => p.isBot).toList();
    if (bots.isEmpty) return const SizedBox(height: 28);
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          for (final b in bots)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AvatarBubble(
                    b.avatar,
                    size: 28,
                    ring: game.finishedBots.contains(b.id)
                        ? AppColors.green
                        : AppColors.outline,
                  ),
                  if (game.finishedBots.contains(b.id))
                    const Positioned(
                      right: -3,
                      bottom: -3,
                      child: Icon(
                        Icons.check_circle,
                        size: 13,
                        color: AppColors.green,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _stopFlash() {
    final l = context.l10n;
    final round = game.lastRound;
    final stopper = round?.stopperId == null
        ? null
        : game.players.firstWhere((p) => p.id == round!.stopperId);
    final text = stopper == null
        ? l.timeUp
        : stopper.isHuman
        ? l.youSaidStop
        : l.saidStop(stopper.name);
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
          if (stopper != null) AvatarBubble(stopper.avatar, size: 72),
          const SizedBox(height: 16),
          GradientText(
            l.stop,
            gradient: AppColors.redGradient,
            style: const TextStyle(fontSize: 96, fontWeight: FontWeight.w900),
          ),
          Text(text, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

/// Avatar of a player id, for result lists.
Player playerById(GameController game, String id) =>
    game.players.firstWhere((p) => p.id == id);
