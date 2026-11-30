import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../audio/sfx.dart';
import '../theme/app_theme.dart';
import 'avatars.dart';

Color _darken(Color c, [double amount = 0.22]) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

/// Chunky 3D button: colored face on a darker edge, pressed down on tap.
/// (Name kept from the first design so every screen uses it.)
class NeonButton extends StatefulWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient = AppColors.greenGradient,
    this.height = 60,
    this.fontSize = 20,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient gradient;
  final double height;
  final double fontSize;
  final bool expand;

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton> {
  bool _down = false;
  static const _depth = 6.0;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final colors = widget.gradient.colors;
    final edge = _darken(colors.last);
    final offset = _down ? _depth - 2 : 0.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                Sfx.play(Sound.tap);
                widget.onPressed!();
              }
            : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: SizedBox(
            height: widget.height + _depth,
            width: widget.expand ? double.infinity : null,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: widget.height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: edge,
                      borderRadius: BorderRadius.circular(widget.height / 2.4),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 70),
                  left: 0,
                  right: 0,
                  top: offset,
                  height: widget.height,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      gradient: enabled
                          ? widget.gradient
                          : const LinearGradient(
                              colors: [Color(0x66FFFFFF), Color(0x55FFFFFF)],
                            ),
                      borderRadius: BorderRadius.circular(widget.height / 2.4),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            color: Colors.white,
                            size: widget.fontSize + 8,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: widget.fontSize,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(
                                  color: edge.withValues(alpha: 0.8),
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
}

/// Frosted glass card on the purple background.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.glow,
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? glow;
  final VoidCallback? onTap;

  /// Solid colorful card instead of glass.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? AppColors.surface : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(
          color:
              glow ??
              Colors.white.withValues(alpha: gradient == null ? 0.22 : 0.4),
          width: glow == null ? 1.5 : 2.5,
        ),
        boxShadow: gradient == null
            ? null
            : [
                BoxShadow(
                  color: _darken(
                    gradient!.colors.last,
                    0.3,
                  ).withValues(alpha: 0.6),
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    if (onTap == null) return card;
    return _Pressable(onTap: onTap!, child: card);
  }
}

class _Pressable extends StatefulWidget {
  const _Pressable({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 90),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Avatar on a rounded pastel tile with a white frame, 3D when available.
class AvatarBubble extends StatelessWidget {
  const AvatarBubble(
    this.emoji, {
    super.key,
    this.size = 44,
    this.ring = Colors.white,
    this.dimmed = false,
  });

  final String emoji;
  final double size;

  /// Frame color (white by default; highlights the current player...).
  final Color ring;
  final bool dimmed;

  String? get _photoUrl => AvatarPhotos.url(emoji);

  @override
  Widget build(BuildContext context) {
    final asset = avatarAsset(emoji);
    // Old dark-theme callers pass the outline color: show white instead.
    final frame = ring == AppColors.outline ? Colors.white : ring;
    return Opacity(
      opacity: dimmed ? 0.4 : 1,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.fromLTRB(size * 0.04, size * 0.06, size * 0.04, 0),
        decoration: BoxDecoration(
          color: pastelFor(emoji),
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(color: frame, width: max(2, size * 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              offset: Offset(0, size * 0.06),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.2),
          child: _photoUrl == null
              ? SvgPicture.asset(asset)
              : Image.network(
                  _photoUrl!,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  errorBuilder: (_, _, _) => SvgPicture.asset(asset),
                ),
        ),
      ),
    );
  }
}

/// Text painted with a gradient (bright by default).
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    required this.style,
    this.gradient = const LinearGradient(
      colors: [Colors.white, Color(0xFFFFE27A)],
    ),
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final Gradient gradient;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Small colored pill. Bright colors get dark text for contrast.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = AppColors.amber});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final muted = color == AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: muted ? AppColors.surfaceHigh : color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: muted ? Colors.white : const Color(0xFF2B1470),
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Purple gradient with concentric circles and twinkling dots, behind every
/// screen.
class AppBackground extends StatefulWidget {
  const AppBackground({super.key});

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect the system "reduce motion" setting.
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still && _c.isAnimating) _c.stop();
    if (!still && !_c.isAnimating) _c.repeat(reverse: true);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _BackgroundPainter(Curves.easeInOut.transform(_c.value)),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ).createShader(rect),
    );
    final center = Offset(size.width / 2, size.height * 0.42);
    final base = size.shortestSide;
    for (var i = 4; i >= 1; i--) {
      final r = base * (0.22 + 0.24 * i) * (1 + 0.015 * t * i);
      canvas.drawCircle(
        center,
        r,
        Paint()..color = Colors.white.withValues(alpha: 0.045),
      );
    }
    final dot = Paint()..color = Colors.white;
    final random = Random(7);
    for (var i = 0; i < 26; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final phase = (t + random.nextDouble()) % 1;
      dot.color = Colors.white.withValues(alpha: 0.08 + 0.25 * phase);
      canvas.drawCircle(p, 1.2 + 1.8 * random.nextDouble(), dot);
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.t != t;
}
