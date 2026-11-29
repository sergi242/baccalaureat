import 'dart:math';

import 'package:flutter/services.dart';

import '../../audio/sfx.dart';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Slot machine style letter draw: letters spin, slow down, and land on
/// [letter] with a bounce. Calls [onDone] when the reveal is over.
class LetterDraw extends StatefulWidget {
  const LetterDraw({
    super.key,
    required this.letter,
    required this.pool,
    required this.onDone,
    this.haptics = true,
    this.title,
    this.subtitle,
  });

  final String letter;
  final List<String> pool;
  final VoidCallback onDone;
  final bool haptics;
  final String? title;
  final String? subtitle;

  @override
  State<LetterDraw> createState() => _LetterDrawState();
}

class _LetterDrawState extends State<LetterDraw> with TickerProviderStateMixin {
  static const _spins = 22;
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final List<String> _sequence;
  int _lastIndex = -1;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _sequence = [
      for (var i = 0; i < _spins; i++)
        widget.pool[random.nextInt(widget.pool.length)],
      widget.letter,
    ];
    Sfx.play(Sound.draw);
    _spin.addListener(_onSpinTick);
    _spin.forward().then((_) async {
      if (!mounted) return;
      if (widget.haptics) HapticFeedback.heavyImpact();
      await _reveal.forward();
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (mounted) widget.onDone();
    });
  }

  int get _index =>
      (Curves.easeOutCubic.transform(_spin.value) * (_sequence.length - 1))
          .round();

  void _onSpinTick() {
    final i = _index;
    if (i != _lastIndex) {
      _lastIndex = i;
      if (widget.haptics && i < _sequence.length - 1) {
        HapticFeedback.selectionClick();
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final landed = _spin.isCompleted;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.subtitle != null)
          Text(
            widget.subtitle!,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
        const SizedBox(height: 8),
        if (widget.title != null)
          Text(widget.title!, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 28),
        AnimatedBuilder(
          animation: _reveal,
          builder: (context, child) {
            final t = Curves.elasticOut.transform(_reveal.value);
            return Transform.scale(scale: 1 + 0.25 * t, child: child);
          },
          child: Container(
            width: 170,
            height: 170,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: landed
                  ? AppColors.primaryGradient
                  : const LinearGradient(
                      colors: [AppColors.surfaceHigh, AppColors.surface],
                    ),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: landed ? Colors.white : AppColors.outline,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: (landed ? AppColors.pink : AppColors.violet)
                      .withValues(alpha: landed ? 0.7 : 0.25),
                  blurRadius: landed ? 50 : 20,
                  spreadRadius: landed ? 6 : 0,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 60),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, -0.4),
                  end: Offset.zero,
                ).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Text(
                _sequence[_index.clamp(0, _sequence.length - 1)],
                key: ValueKey(_index),
                style: const TextStyle(
                  fontSize: 110,
                  height: 1,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
