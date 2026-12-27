import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../data/learning_data.dart';
import '../models/topic_models.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import '../widgets/stat_summary_card.dart';

/// Milk & Dark Chocolate dashboard with welcome greeting, Voice Conversation,
/// AI Practice, Daily Vocabulary, Daily Phrase, Learning Progress, and Profile.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.onExploreTopics,
    required this.onStartPractice,
    this.ttsController,
    this.userName = 'Learner',
    this.onOpenVoice,
    this.onViewProgress,
    this.onOpenVocabulary,
    this.onOpenSpeakingPractice,
    this.onOpenBeginnerQa,
    this.onOpenProfile,
    this.onOpenStreak,
    this.onOpenTopic,
  });

  final ProgressRepository repository;
  final TtsController? ttsController;
  final String userName;
  final VoidCallback onExploreTopics;
  final VoidCallback onStartPractice;
  final VoidCallback? onOpenVoice;
  final VoidCallback? onViewProgress;
  final VoidCallback? onOpenVocabulary;
  final VoidCallback? onOpenSpeakingPractice;
  final VoidCallback? onOpenBeginnerQa;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenStreak;
  final ValueChanged<ConversationTopic>? onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final progress = repository.state;
    final today = DateTime.now();
    final phrase = dailyPhrase(today);
    final dailyWord = dailyVocabularyWord(today);
    final recommendedTopic = nextRecommendedTopic(progress.completedTopicIds);
    final category = categoryForTopic(recommendedTopic);
    final categoryKey = category?.categoryKey ?? '';
    final categoryAccent = semantic.accentForCategory(categoryKey);
    final categoryContainer = semantic.containerForCategory(categoryKey);

    final topicRatio = curriculumTopics.isEmpty
        ? 0.0
        : progress.completedTopicsCount / curriculumTopics.length;
    final phraseRatio = allCurriculumPhrases.isEmpty
        ? 0.0
        : progress.learnedPhrasesCount / allCurriculumPhrases.length;
    final wordRatio = dailyVocabularyWords.isEmpty
        ? 0.0
        : progress.learnedWordsCount / dailyVocabularyWords.length;
    final overallMastery =
        (topicRatio * 0.45) + (phraseRatio * 0.3) + (wordRatio * 0.25);

    final topicGoal = progress.dailyTopicGoal;
    final wordGoal = progress.dailyWordGoal;
    final speakingGoal = progress.dailySpeakingGoal;
    final topicDone = progress.completedTopicsCount >= topicGoal;
    final wordsDone = progress.learnedWordsCount >= wordGoal;
    final speakingDone = progress.practicedPhrasesCount >= speakingGoal;
    final goalsCompleted =
        (topicDone ? 1 : 0) + (wordsDone ? 1 : 0) + (speakingDone ? 1 : 0);
    final currentStreak = progress.currentStreak(today: today);
    final studiedToday = progress.studiedOn(today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        FadeSlideEntrance(
          child: GradientHeroBanner(
            gradient: semantic.heroGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroBadgePill(
                  icon: Icons.phone_in_talk_rounded,
                  label: 'WELCOME BACK, ${userName.toUpperCase()}',
                ),
                const SizedBox(height: 16),
                Text(
                  'Speak clearly on every phone call.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.55,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Practice real English conversations with your voice, build daily vocabulary, and track every milestone offline.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.87),
                    height: 1.48,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: onOpenVoice ?? onStartPractice,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF7E8D8),
                        foregroundColor: const Color(0xFF2E170B),
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.mic_rounded, size: 18),
                      label: const Text('Voice Conversation'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onExploreTopics,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.42),
                        ),
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: const Text('Browse Topics'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Daily Study Streak
        PremiumSurfaceCard(
          key: const ValueKey('home_streak_card'),
          accentColor: semantic.caramel,
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          onTap: onOpenStreak,
          child: Row(
            children: [
              AccentIconBadge(
                icon: Icons.local_fire_department_rounded,
                color: semantic.caramel,
                backgroundColor: semantic.violetContainer,
                size: 44,
                iconSize: 22,
                borderRadius: 13,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Streak',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentStreak == 0
                          ? 'Start your streak with one lesson today'
                          : '$currentStreak day${currentStreak == 1 ? '' : 's'} in a row · Longest ${progress.longestStreak}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MetaPill(
                icon: studiedToday
                    ? Icons.check_circle_rounded
                    : Icons.local_fire_department_outlined,
                label: studiedToday ? 'Today done' : 'Study today',
                backgroundColor: studiedToday
                    ? semantic.successContainer
                    : semantic.warningContainer,
                foregroundColor: studiedToday ? semantic.teal : semantic.caramel,
              ),
              if (onOpenStreak != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: semantic.textMuted,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Learning Categories Grid
        SectionHeader(
          title: 'Learning Categories',
          subtitle: 'Choose what you want to practice today',
          accentColor: semantic.milkChocolate,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DashboardTile(
                icon: Icons.mic_rounded,
                title: 'Voice Chat',
                subtitle: 'Live STT + TTS',
                accent: semantic.darkChocolate,
                container: semantic.infoContainer,
                onTap: onOpenVoice ?? onStartPractice,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DashboardTile(
                icon: Icons.psychology_outlined,
                title: 'AI Practice',
                subtitle: '6 roleplay scenes',
                accent: semantic.caramel,
                container: semantic.violetContainer,
                onTap: onStartPractice,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _DashboardTile(
                icon: Icons.auto_stories_outlined,
                title: 'Vocabulary',
                subtitle: 'Words & sentences',
                accent: semantic.teal,
                container: semantic.successContainer,
                onTap: onOpenVocabulary ?? onExploreTopics,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DashboardTile(
                icon: Icons.record_voice_over_outlined,
                title: 'Pronunciation',
                subtitle: 'Listen & repeat',
                accent: semantic.coral,
                container: semantic.coralContainer,
                onTap: onOpenSpeakingPractice ?? onStartPractice,
              ),
            ),
          ],
        ),
        if (onOpenBeginnerQa != null) ...[
          const SizedBox(height: 10),
          PremiumSurfaceCard(
            key: const ValueKey('home_beginner_qa_card'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: onOpenBeginnerQa,
            child: Row(
              children: [
                AccentIconBadge(
                  icon: Icons.question_answer_outlined,
                  color: semantic.milkChocolate,
                  backgroundColor: semantic.infoContainer,
                  size: 40,
                  iconSize: 20,
                  borderRadius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Beginner Q&A',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '8 everyday conversations with simple Q&A and audio',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: semantic.textMuted,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),

        // Daily Goals
        SectionHeader(
          title: 'Daily Goals',
          subtitle: 'Small steps to build your English habit',
          accentColor: semantic.teal,
          trailing: MetaPill(
            label: '$goalsCompleted of 3 done',
            backgroundColor: goalsCompleted == 3
                ? semantic.successContainer
                : semantic.subtleSurface,
            foregroundColor:
                goalsCompleted == 3 ? semantic.teal : semantic.textMuted,
          ),
        ),
        const SizedBox(height: 12),
        PremiumSurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              _DailyGoalRow(
                label: 'Complete a topic',
                progressText:
                    '${progress.completedTopicsCount.clamp(0, topicGoal)}/$topicGoal',
                value:
                    (progress.completedTopicsCount / topicGoal).clamp(0.0, 1.0),
                done: topicDone,
                color: semantic.milkChocolate,
                onTap: onExploreTopics,
              ),
              const SizedBox(height: 14),
              _DailyGoalRow(
                label: 'Learn new words',
                progressText:
                    '${progress.learnedWordsCount.clamp(0, wordGoal)}/$wordGoal',
                value: (progress.learnedWordsCount / wordGoal).clamp(0.0, 1.0),
                done: wordsDone,
                color: semantic.teal,
                onTap: onOpenVocabulary ?? onViewProgress,
              ),
              const SizedBox(height: 14),
              _DailyGoalRow(
                label: 'Practice spoken phrases',
                progressText:
                    '${progress.practicedPhrasesCount.clamp(0, speakingGoal)}/$speakingGoal',
                value: (progress.practicedPhrasesCount / speakingGoal)
                    .clamp(0.0, 1.0),
                done: speakingDone,
                color: semantic.caramel,
                onTap: onOpenSpeakingPractice ?? onStartPractice,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Learning Progress Snapshot
        SectionHeader(
          title: 'Your Progress',
          subtitle: 'Offline progress across modules, phrases & words',
          accentColor: semantic.caramel,
        ),
        const SizedBox(height: 12),
        PremiumSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          onTap: onViewProgress,
          child: Row(
            children: [
              AnimatedProgressRing(
                value: overallMastery,
                size: 64,
                strokeWidth: 6.5,
                activeColor: semantic.milkChocolate,
                trackColor: semantic.cardBorder,
                gradientColors: [
                  semantic.darkChocolate,
                  semantic.milkChocolate,
                  semantic.teal,
                ],
                center: Text(
                  '${(overallMastery * 100).round()}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course Mastery',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${progress.completedTopicsCount} topics · ${progress.learnedWordsCount} words · ${progress.conversationSessionsCount} voice chats saved',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (onViewProgress != null)
                Icon(Icons.chevron_right_rounded, color: semantic.textMuted),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatSummaryCard(
                icon: Icons.task_alt_rounded,
                label: 'Topics',
                value:
                    '${progress.completedTopicsCount}/${curriculumTopics.length}',
                caption: 'completed',
                accentColor: semantic.milkChocolate,
                progressValue: topicRatio,
                onTap: onExploreTopics,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatSummaryCard(
                icon: Icons.auto_stories_outlined,
                label: 'Words',
                value: '${progress.learnedWordsCount}',
                caption: 'of ${dailyVocabularyWords.length} learned',
                accentColor: semantic.teal,
                progressValue: wordRatio,
                onTap: onOpenVocabulary ?? onViewProgress,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatSummaryCard(
                icon: Icons.mic_none_rounded,
                label: 'Spoken',
                value: '${progress.practicedPhrasesCount}',
                caption: 'drills done',
                accentColor: semantic.coral,
                progressValue: progress.practicedPhrasesCount == 0
                    ? 0
                    : (progress.practicedPhrasesCount / 12).clamp(0.15, 1.0),
                onTap: onOpenSpeakingPractice ?? onStartPractice,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Daily English Word
        PremiumSurfaceCard(
          accentColor: semantic.teal,
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
          onTap: onOpenVocabulary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AccentIconBadge(
                    icon: Icons.auto_stories_rounded,
                    color: semantic.teal,
                    backgroundColor: semantic.successContainer,
                    size: 38,
                    iconSize: 19,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily English Word',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.teal,
                          ),
                        ),
                        Text(
                          '${dailyWord.word}  ·  ${dailyWord.phonetic}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (ttsController != null)
                    IconButton(
                      tooltip: 'Listen to daily word',
                      onPressed: () {
                        ttsController!.speak(
                          '${dailyWord.word}. ${dailyWord.example}',
                          id: 'daily_word',
                          rate: progress.speechRate,
                        );
                      },
                      icon: Icon(
                        Icons.volume_up_rounded,
                        color: semantic.teal,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(dailyWord.meaning, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                '"${dailyWord.example}"',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: semantic.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Daily Telephone Phrase
        PremiumSurfaceCard(
          accentColor: semantic.caramel,
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
          onTap: () {
            final sourceTopic = findTopicById(phrase.topicId);
            if (sourceTopic != null) {
              (onOpenTopic ?? (_) => onExploreTopics())(sourceTopic);
            } else {
              onExploreTopics();
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AccentIconBadge(
                    icon: Icons.format_quote_rounded,
                    color: semantic.caramel,
                    backgroundColor: semantic.violetContainer,
                    size: 38,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Daily Telephone Phrase',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (ttsController != null)
                    IconButton(
                      tooltip: 'Listen to daily phrase',
                      onPressed: () {
                        ttsController!.speak(
                          phrase.phrase,
                          id: 'daily_phrase',
                          rate: progress.speechRate,
                        );
                      },
                      icon: Icon(
                        Icons.volume_up_rounded,
                        color: semantic.caramel,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: semantic.violetContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  '"${phrase.phrase}"',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      phrase.meaning,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'View in topic',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: semantic.caramel,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: semantic.caramel,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Quick Resume Card
        PremiumSurfaceCard(
          accentColor: categoryAccent,
          padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AccentIconBadge(
                    icon: iconForCategory(categoryKey),
                    color: categoryAccent,
                    backgroundColor: categoryContainer,
                    size: 38,
                    iconSize: 19,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QUICK RESUME',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: categoryAccent,
                          ),
                        ),
                        Text(
                          recommendedTopic.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                recommendedTopic.overview,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => (onOpenTopic ?? (_) => onExploreTopics())(
                    recommendedTopic,
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Open Topic'),
                ),
              ),
            ],
          ),
        ),
        if (onOpenProfile != null) ...[
          const SizedBox(height: 14),
          PremiumSurfaceCard(
            onTap: onOpenProfile,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                AccentIconBadge(
                  icon: Icons.settings_outlined,
                  color: semantic.milkChocolate,
                  size: 38,
                  iconSize: 19,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile & Settings',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        'Theme, voice speed, account & API info',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: semantic.textMuted),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DailyGoalRow extends StatelessWidget {
  const _DailyGoalRow({
    required this.label,
    required this.progressText,
    required this.value,
    required this.done,
    required this.color,
    this.onTap,
  });

  final String label;
  final String progressText;
  final double value;
  final bool done;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: done ? semantic.teal : semantic.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: done
                        ? semantic.textMuted
                        : theme.colorScheme.onSurface,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Text(
                progressText,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: done ? semantic.teal : semantic.textMuted,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          AnimatedGradientBar(
            value: value,
            height: 6,
            colors: [done ? semantic.teal : color],
          ),
        ],
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.container,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color container;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      onTap: onTap,
      child: Row(
        children: [
          AccentIconBadge(
            icon: icon,
            color: accent,
            backgroundColor: container,
            size: 40,
            iconSize: 20,
            borderRadius: 12,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: semantic.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
