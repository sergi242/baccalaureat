import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'avatars.dart';
import 'neon.dart';

class RadarPlayer {
  const RadarPlayer({
    required this.key,
    required this.avatar,
    required this.name,
    this.badge,
    this.country,
    this.frame = Colors.white,
    this.onTap,
    this.dimmed = false,
  });

  final String key;
  final String avatar;
  final String name;

  /// Small label under the name ("2/8", "Hôte"...).
  final String? badge;

  /// Country shown as a small flag next to the badge.
  final String? country;
  final Color frame;
  final VoidCallback? onTap;
  final bool dimmed;
}

/// Players around a pulsing "Vs." circle. The first player (you) sits just
/// above the center, the others on the rings.
class RadarRoom extends StatefulWidget {
  const RadarRoom({
    super.key,
    required this.players,
    this.center = 'Vs.',
    this.scanning = false,
    this.height = 380,
  });

  final List<RadarPlayer> players;
  final String center;

  /// Shows a rotating sweep (looking for rooms).
  final bool scanning;
  final double height;

  @override
  State<RadarRoom> createState() => _RadarRoomState();
}

/// Slots as fractions of the radar box, like the reference layout.
const _slots = [
  Offset(0.50, 0.17),
  Offset(0.18, 0.20),
  Offset(0.83, 0.12),
  Offset(0.77, 0.70),
  Offset(0.25, 0.80),
  Offset(0.10, 0.52),
  Offset(0.90, 0.42),
  Offset(0.52, 0.93),
  Offset(0.90, 0.88),
  Offset(0.33, 0.55),
];

class _RadarRoomState extends State<RadarRoom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final h = box.maxHeight;
          const tile = 66.0;
          const label = 112.0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => CustomPaint(
                    painter: _RingsPainter(_c.value, widget.scanning),
                  ),
                ),
              ),
              Center(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, child) => Transform.scale(
                    scale: 1 + 0.04 * sin(_c.value * 2 * pi),
                    child: child,
                  ),
                  child: Container(
                    width: 96,
                    height: 96,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.25),
                          spreadRadius: 12,
                        ),
                      ],
                    ),
                    child: Text(
                      widget.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppColors.bgBottom,
                      ),
                    ),
                  ),
                ),
              ),
              for (final (i, p) in widget.players.take(_slots.length).indexed)
                Positioned(
                  key: ValueKey(p.key),
                  left: (_slots[i].dx * w - label / 2).clamp(
                    -10,
                    w - label + 10,
                  ),
                  top: (_slots[i].dy * h - tile / 2).clamp(0, h - tile - 40),
                  width: label,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder: (context, t, child) =>
                        Transform.scale(scale: t, child: child),
                    child: GestureDetector(
                      onTap: p.onTap,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AvatarBubble(
                            p.avatar,
                            size: tile,
                            ring: p.frame,
                            dimmed: p.dimmed,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(
                                  color: Color(0x55000000),
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                          if (p.badge != null)
                            Text.rich(
                              TextSpan(
                                children: [
                                  if (p.country != null) ...[
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: FlagIcon(p.country, size: 13),
                                    ),
                                    const TextSpan(text: ' '),
                                  ],
                                  TextSpan(text: p.badge),
                                ],
                              ),

                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.t, this.scanning);

  final double t;
  final bool scanning;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.longestSide * 0.62;
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.07);
    for (final f in [1.0, 0.72, 0.46]) {
      canvas.drawCircle(c, maxR * f, fill);
    }
    // Expanding pulse.
    final pulse = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withValues(alpha: 0.35 * (1 - t));
    canvas.drawCircle(c, 50 + (maxR - 50) * t, pulse);
    if (scanning) {
      final sweep = Paint()
        ..shader = SweepGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.22),
          ],
          transform: GradientRotation(t * 2 * pi),
        ).createShader(Rect.fromCircle(center: c, radius: maxR));
      canvas.drawCircle(c, maxR, sweep);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.t != t;
}
