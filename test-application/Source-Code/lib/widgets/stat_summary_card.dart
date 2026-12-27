import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'design_elements.dart';

class StatSummaryCard extends StatelessWidget {
  const StatSummaryCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.accentColor,
    this.progressValue,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final Color? accentColor;
  final double? progressValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final effectiveAccent = accentColor ?? theme.colorScheme.primary;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      borderRadius: 18,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccentIconBadge(
            icon: icon,
            color: effectiveAccent,
            size: 36,
            iconSize: 18,
            borderRadius: 11,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: semantic.textMuted,
              ),
            ),
          ],
          if (progressValue != null) ...[
            const SizedBox(height: 10),
            AnimatedGradientBar(
              value: progressValue!,
              height: 4,
              colors: [effectiveAccent, effectiveAccent.withValues(alpha: 0.65)],
            ),
          ],
        ],
      ),
    );
  }
}
