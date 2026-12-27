import 'package:material_ui/material_ui.dart';

import '../models/topic_models.dart';
import '../theme/app_theme.dart';
import 'design_elements.dart';

class PhraseTile extends StatelessWidget {
  const PhraseTile({
    super.key,
    required this.phrase,
    required this.isLearned,
    required this.isBookmarked,
    required this.onToggleLearned,
    required this.onToggleBookmarked,
    this.onListen,
    this.onPracticeSpeaking,
  });

  final PhraseItem phrase;
  final bool isLearned;
  final bool isBookmarked;
  final VoidCallback onToggleLearned;
  final VoidCallback onToggleBookmarked;
  final VoidCallback? onListen;
  final VoidCallback? onPracticeSpeaking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    final (badgeFg, badgeBg) = switch (phrase.politenessLevel) {
      PolitenessLevel.formal => (semantic.violet, semantic.violetContainer),
      PolitenessLevel.neutral => (semantic.royalBlue, semantic.infoContainer),
      PolitenessLevel.casual => (semantic.teal, semantic.successContainer),
    };

    final accentColor = isLearned
        ? semantic.teal
        : isBookmarked
            ? semantic.coral
            : null;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 15, 15, 12),
      borderRadius: 16,
      showShadow: false,
      backgroundColor: isLearned
          ? semantic.successContainer.withValues(alpha: 0.4)
          : semantic.subtleSurface.withValues(alpha: 0.65),
      borderColor: isLearned
          ? semantic.teal.withValues(alpha: 0.3)
          : isBookmarked
              ? semantic.coral.withValues(alpha: 0.28)
              : semantic.cardBorder,
      accentColor: accentColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '"${phrase.phrase}"',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.38,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              MetaPill(
                label: phrase.politenessLevel.label,
                backgroundColor: badgeBg,
                foregroundColor: badgeFg,
                borderColor: badgeFg.withValues(alpha: 0.2),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            phrase.meaning,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            phrase.usageContext,
            style: theme.textTheme.bodySmall?.copyWith(
              color: semantic.textMuted,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (onListen != null)
                _ToggleActionPill(
                  onPressed: onListen!,
                  isActive: false,
                  activeColor: semantic.milkChocolate,
                  activeBg: semantic.infoContainer,
                  icon: Icons.volume_up_outlined,
                  label: 'Listen',
                ),
              if (onPracticeSpeaking != null)
                _ToggleActionPill(
                  onPressed: onPracticeSpeaking!,
                  isActive: false,
                  activeColor: semantic.caramel,
                  activeBg: semantic.violetContainer,
                  icon: Icons.mic_none_rounded,
                  label: 'Speak',
                ),
              _ToggleActionPill(
                key: ValueKey('${phrase.id}_learned'),
                onPressed: onToggleLearned,
                isActive: isLearned,
                activeColor: semantic.teal,
                activeBg: semantic.successContainer,
                icon: isLearned
                    ? Icons.check_circle_rounded
                    : Icons.check_circle_outline_rounded,
                label: isLearned ? 'Learned' : 'Mark learned',
              ),
              _ToggleActionPill(
                key: ValueKey('${phrase.id}_bookmarked'),
                onPressed: onToggleBookmarked,
                isActive: isBookmarked,
                activeColor: semantic.coral,
                activeBg: semantic.coralContainer,
                icon: isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                label: isBookmarked ? 'Saved' : 'Bookmark',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleActionPill extends StatelessWidget {
  const _ToggleActionPill({
    super.key,
    required this.onPressed,
    required this.isActive,
    required this.activeColor,
    required this.activeBg,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final bool isActive;
  final Color activeColor;
  final Color activeBg;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final fg = isActive ? activeColor : semantic.textMuted;

    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17, color: fg),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
          color: fg,
        ),
      ),
      style: TextButton.styleFrom(
        backgroundColor:
            isActive ? activeBg : Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isActive
                ? activeColor.withValues(alpha: 0.35)
                : semantic.cardBorder,
          ),
        ),
      ),
    );
  }
}
