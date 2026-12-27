import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../models/topic_models.dart';
import '../theme/app_theme.dart';
import 'design_elements.dart';

class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.topic,
    required this.category,
    required this.isCompleted,
    required this.onTap,
  });

  final ConversationTopic topic;
  final TopicCategory? category;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final categoryKey = category?.categoryKey ?? '';
    final icon = iconForCategory(categoryKey);
    final accent = semantic.accentForCategory(categoryKey);
    final accentContainer = semantic.containerForCategory(categoryKey);
    final difficultyAccent = semantic.accentForDifficulty(topic.difficulty);
    final difficultyContainer =
        semantic.containerForDifficulty(topic.difficulty);

    return PremiumSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
      accentColor: isCompleted ? semantic.teal : accent,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentIconBadge(
                icon: icon,
                color: isCompleted ? Colors.white : accent,
                backgroundColor: isCompleted ? semantic.teal : accentContainer,
                size: 44,
                iconSize: 21,
                borderRadius: 14,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (category?.title ?? 'Telephone Practice').toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.75,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      topic.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? semantic.successContainer
                      : semantic.subtleSurface,
                  border: Border.all(
                    color: isCompleted
                        ? semantic.teal.withValues(alpha: 0.45)
                        : semantic.cardBorder,
                  ),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_rounded
                      : Icons.arrow_outward_rounded,
                  size: 16,
                  color: isCompleted ? semantic.teal : semantic.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            topic.overview,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.46,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              MetaPill(
                label: topic.difficulty,
                backgroundColor: difficultyContainer,
                foregroundColor: difficultyAccent,
                borderColor: difficultyAccent.withValues(alpha: 0.2),
              ),
              MetaPill(
                icon: Icons.chat_bubble_outline_rounded,
                label: '${topic.keyPhrases.length} phrases',
                foregroundColor: semantic.textMuted,
              ),
              MetaPill(
                icon: Icons.quiz_outlined,
                label: '${topic.practicePrompts.length} prompts',
                foregroundColor: semantic.textMuted,
              ),
              if (isCompleted)
                MetaPill(
                  icon: Icons.task_alt_rounded,
                  label: 'Completed',
                  backgroundColor: semantic.successContainer,
                  foregroundColor: semantic.teal,
                  borderColor: semantic.teal.withValues(alpha: 0.25),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: semantic.cardBorder.withValues(alpha: 0.7)),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${topic.exampleDialogue.length} dialogue turns · ${topic.guidanceTips.length} coaching tips',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: semantic.textMuted,
                ),
              ),
              const Spacer(),
              Text(
                'Open guidance',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 15, color: accent),
            ],
          ),
        ],
      ),
    );
  }
}
