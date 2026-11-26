import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Circular countdown that turns amber then red and pulses at the end.
class CountdownRing extends StatefulWidget {
  const CountdownRing({
    super.key,
    required this.secondsLeft,
    required this.totalSeconds,
    this.size = 64,
  });

  final int secondsLeft;
  final int totalSeconds;
  final double size;

  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void didUpdateWidget(CountdownRing old) {
    super.didUpdateWidget(old);
    if (widget.secondsLeft != old.secondsLeft && widget.secondsLeft <= 10) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color get _color {
    if (widget.secondsLeft <= 10) return AppColors.red;
    if (widget.secondsLeft <= widget.totalSeconds / 3) return AppColors.amber;
    return AppColors.cyan;
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.totalSeconds == 0
        ? 0.0
        : widget.secondsLeft / widget.totalSeconds;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final scale = 1 + 0.12 * sin(_pulse.value * pi);
        return Transform.scale(scale: scale, child: child);
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: progress),
          duration: const Duration(milliseconds: 900),
          builder: (context, value, _) => CustomPaint(
            painter: _RingPainter(value, _color),
            child: Center(
              child: Text(
                '${widget.secondsLeft}',
                style: TextStyle(
                  color: _color,
                  fontSize: widget.size * 0.34,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
      arcRect,
      0,
      2 * pi,
      false,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      arcRect,
      -pi / 2,
      2 * pi * progress.clamp(0, 1),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
