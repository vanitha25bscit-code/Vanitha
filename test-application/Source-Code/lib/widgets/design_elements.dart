import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Centers page content and caps its width on tablets, foldables, and web.
class AppContentFrame extends StatelessWidget {
  const AppContentFrame({
    super.key,
    required this.child,
    this.maxWidth = 760,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Clean flat rounded card with crisp hairline border.
class PremiumSurfaceCard extends StatelessWidget {
  const PremiumSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 18,
    this.backgroundColor,
    this.borderColor,
    this.accentColor,
    this.onTap,
    this.showShadow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? accentColor;
  final VoidCallback? onTap;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final radius = BorderRadius.circular(borderRadius);

    final inner = Padding(
      padding: padding,
      child: child,
    );

    final decorated = accentColor != null
        ? ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                inner,
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          )
        : inner;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? semantic.cardBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: decorated,
              )
            : decorated,
      ),
    );
  }
}

/// Clean flat hero banner with no decorative rings, waves, or shadows.
class GradientHeroBanner extends StatelessWidget {
  const GradientHeroBanner({
    super.key,
    required this.gradient,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderRadius = 20,
    this.showWave = false,
  });

  final Gradient gradient;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool showWave;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: radius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Compact minimalist acoustic equalizer bars representing voice communication.
class AcousticWaveGraphic extends StatelessWidget {
  const AcousticWaveGraphic({
    super.key,
    required this.color,
    this.width = 48,
    this.height = 24,
    this.opacity = 0.72,
  });

  final Color color;
  final double width;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _AcousticWaveBarsPainter(
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}

class _AcousticWaveBarsPainter extends CustomPainter {
  const _AcousticWaveBarsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const heights = [0.28, 0.56, 0.92, 0.64, 0.98, 0.48, 0.72, 0.34];
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.fill;

    final barWidth = size.width / (heights.length * 1.85);
    final gap = (size.width - barWidth * heights.length) / (heights.length - 1);

    for (var i = 0; i < heights.length; i++) {
      final h = size.height * heights[i];
      final left = i * (barWidth + gap);
      final top = (size.height - h) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barWidth, h),
          Radius.circular(barWidth),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AcousticWaveBarsPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Static circular mastery/score ring with rounded stroke caps (no animation).
class AnimatedProgressRing extends StatelessWidget {
  const AnimatedProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
    this.gradientColors,
    this.center,
    this.duration = Duration.zero,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;
  final List<Color>? gradientColors;
  final Widget? center;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ProgressRingPainter(
              value: clamped,
              strokeWidth: strokeWidth,
              activeColor: activeColor,
              trackColor: trackColor,
              gradientColors: null,
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.value,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
    this.gradientColors,
  });

  final double value;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;
  final List<Color>? gradientColors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = strokeWidth / 2;
    final arcRect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, 0, math.pi * 2, false, trackPaint);

    if (value <= 0.001) return;

    final sweepPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (gradientColors != null && gradientColors!.length >= 2) {
      sweepPaint.shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: gradientColors!,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    } else {
      sweepPaint.color = activeColor;
    }

    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      sweepPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}

/// Static flat linear progress bar for sessions and module mastery (no animation).
class AnimatedGradientBar extends StatelessWidget {
  const AnimatedGradientBar({
    super.key,
    required this.value,
    this.height = 6,
    this.borderRadius = 999,
    this.colors,
    this.trackColor,
    this.duration = Duration.zero,
  });

  final double value;
  final double height;
  final double borderRadius;
  final List<Color>? colors;
  final Color? trackColor;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final clamped = value.clamp(0.0, 1.0);
    final fillColor = (colors != null && colors!.isNotEmpty)
        ? colors!.first
        : semantic.milkChocolate;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: trackColor ?? semantic.cardBorder.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: clamped,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
        ),
      ),
    );
  }
}

/// Refined editorial pill badge for metadata (category, difficulty, politeness).
class MetaPill extends StatelessWidget {
  const MetaPill({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final fg = foregroundColor ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final bg = backgroundColor ?? semantic.subtleSurface;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor ?? fg.withValues(alpha: 0.16),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.08,
              color: fg,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Editorial section heading with optional muted subtitle and trailing slot.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.accentColor,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (accentColor != null) ...[
                    Container(
                      width: 4,
                      height: 16,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.25,
                      ),
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}

/// Subtle icon container with rounded squircle geometry and tinted fill.
class AccentIconBadge extends StatelessWidget {
  const AccentIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.backgroundColor,
    this.size = 42,
    this.iconSize = 21,
    this.borderRadius = 13,
  });

  final IconData icon;
  final Color color;
  final Color? backgroundColor;
  final double size;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: color.withValues(alpha: 0.18), width: 0.8),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

/// Translucent hero pill used on dark gradient banners.
class HeroBadgePill extends StatelessWidget {
  const HeroBadgePill({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: Colors.white.withValues(alpha: 0.94)),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Static wrapper kept for API compatibility (no entrance animation).
class FadeSlideEntrance extends StatelessWidget {
  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.offsetY = 0,
    this.duration = Duration.zero,
  });

  final Widget child;
  final double offsetY;
  final Duration duration;

  @override
  Widget build(BuildContext context) => child;
}
