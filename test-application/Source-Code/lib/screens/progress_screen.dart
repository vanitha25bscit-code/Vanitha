import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../data/learning_data.dart';
import '../models/topic_models.dart';
import '../services/auth_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import '../widgets/stat_summary_card.dart';

enum ProgressPhraseFilter { learned, bookmarked }

/// Offline progress dashboard with profile summary, theme settings, voice
/// history, and reset workflow.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({
    super.key,
    required this.repository,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.authService,
    this.ttsController,
    this.onOpenTopic,
    this.onStartSimulator,
    this.onExploreTopics,
    this.onOpenProfile,
    this.onOpenHistory,
    this.onOpenStreak,
  });

  final ProgressRepository repository;
  final AuthService? authService;
  final TtsController? ttsController;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<ConversationTopic>? onOpenTopic;
  final ValueChanged<ConversationTopic>? onStartSimulator;
  final VoidCallback? onExploreTopics;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenStreak;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  ProgressPhraseFilter _phraseFilter = ProgressPhraseFilter.learned;
  bool _isResetting = false;
  final GlobalKey _phraseBankKey = GlobalKey();

  void _showPhraseFilter(ProgressPhraseFilter filter) {
    setState(() => _phraseFilter = filter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bankContext = _phraseBankKey.currentContext;
      if (bankContext == null) return;
      Scrollable.ensureVisible(
        bankContext,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: 0.06,
      );
    });
  }

  void _showFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final semantic = context.semanticColors;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? semantic.coral : null,
        ),
      );
  }

  List<PhraseItem> _filteredPhrases(
    Set<String> learnedIds,
    Set<String> bookmarkedIds,
  ) {
    final ids = _phraseFilter == ProgressPhraseFilter.learned
        ? learnedIds
        : bookmarkedIds;
    return ids.map(findPhraseById).whereType<PhraseItem>().toList();
  }

  Future<void> _confirmReset(BuildContext context) async {
    if (_isResetting) return;
    final semantic = context.semanticColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset learning record?'),
        content: const Text(
          'This clears completed topics, learned and bookmarked phrases, notes, and practice history from this device. Theme settings stay unchanged.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: semantic.coral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isResetting = true);
    try {
      await widget.repository.resetLearnerData();
      if (widget.repository.lastError != null) {
        _showFeedback('Could not reset learning record.', isError: true);
      } else {
        _showFeedback('Learning record reset. Theme setting kept.');
      }
    } finally {
      if (mounted) setState(() => _isResetting = false);
    }
  }

  Future<void> _removeFilteredPhrase(PhraseItem phrase) async {
    final isLearnedFilter = _phraseFilter == ProgressPhraseFilter.learned;
    if (isLearnedFilter) {
      await widget.repository.togglePhraseLearned(phrase.id);
      _showFeedback(
        widget.repository.lastError != null
            ? 'Could not update phrase.'
            : 'Removed from learned phrases',
        isError: widget.repository.lastError != null,
      );
    } else {
      await widget.repository.togglePhraseBookmarked(phrase.id);
      _showFeedback(
        widget.repository.lastError != null
            ? 'Could not update bookmark.'
            : 'Bookmark removed',
        isError: widget.repository.lastError != null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final semantic = context.semanticColors;
        final progress = widget.repository.state;
        final phrases = _filteredPhrases(
          progress.learnedPhraseIds,
          progress.bookmarkedPhraseIds,
        );
        final completedTopics = progress.completedTopicIds
            .map(findTopicById)
            .whereType<ConversationTopic>()
            .toList();
        final notes = progress.topicNotes.entries.toList();

        final hasLearnerData = progress.completedTopicsCount > 0 ||
            progress.learnedPhrasesCount > 0 ||
            progress.bookmarkedPhrasesCount > 0 ||
            progress.practiceHistory.isNotEmpty ||
            progress.topicNotes.isNotEmpty;

        final topicRatio = curriculumTopics.isEmpty
            ? 0.0
            : progress.completedTopicsCount / curriculumTopics.length;
        final phraseRatio = allCurriculumPhrases.isEmpty
            ? 0.0
            : progress.learnedPhrasesCount / allCurriculumPhrases.length;
        final overallMastery = (topicRatio * 0.65) + (phraseRatio * 0.35);
        final today = DateTime.now();
        final currentStreak = progress.currentStreak(today: today);
        final studiedToday = progress.studiedOn(today);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideEntrance(
                child: GradientHeroBanner(
                  gradient: semantic.progressGradient,
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HeroBadgePill(
                              icon: Icons.offline_pin_rounded,
                              label: 'LOCAL RECORD',
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Offline-First Progress Record',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.35,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Everything below is stored locally on this device. No login and no network connection are required.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.86),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      AnimatedProgressRing(
                        value: overallMastery,
                        size: 76,
                        strokeWidth: 7,
                        activeColor: Colors.white,
                        trackColor: Colors.white.withValues(alpha: 0.2),
                        gradientColors: const [
                          Colors.white,
                          Color(0xFF7CE7DC),
                          Colors.white,
                        ],
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(overallMastery * 100).round()}%',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              'mastery',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SectionHeader(
                title: 'Learning Summary',
                subtitle: 'Your completed lessons and speaking activity',
                accentColor: semantic.teal,
              ),
              const SizedBox(height: 10),
              PremiumSurfaceCard(
                key: const ValueKey('progress_learning_summary_card'),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _SummaryProgressRow(
                      icon: Icons.task_alt_rounded,
                      label: 'Completed Lessons',
                      valueText:
                          '${progress.completedTopicsCount} / ${curriculumTopics.length}',
                      progress: topicRatio,
                      color: semantic.milkChocolate,
                    ),
                    const SizedBox(height: 14),
                    _SummaryProgressRow(
                      icon: Icons.mic_rounded,
                      label: 'Speaking Practice',
                      valueText:
                          '${progress.practicedPhrasesCount} drills · ${progress.conversationSessionsCount} chats',
                      progress: progress.practicedPhrasesCount == 0
                          ? 0
                          : (progress.practicedPhrasesCount / 12)
                              .clamp(0.1, 1.0),
                      color: semantic.coral,
                    ),
                    const SizedBox(height: 14),
                    _SummaryProgressRow(
                      icon: Icons.trending_up_rounded,
                      label: 'Overall Learning Progress',
                      valueText: '${(overallMastery * 100).round()}%',
                      progress: overallMastery,
                      color: semantic.teal,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PremiumSurfaceCard(
                key: const ValueKey('progress_streak_card'),
                accentColor: semantic.caramel,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                onTap: widget.onOpenStreak,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.local_fire_department_rounded,
                      color: semantic.caramel,
                      backgroundColor: semantic.violetContainer,
                      size: 40,
                      iconSize: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Study Streak',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            currentStreak == 0
                                ? 'No active streak yet · ${progress.studyDates.length} total study days'
                                : '$currentStreak day${currentStreak == 1 ? '' : 's'} in a row · Longest ${progress.longestStreak} · ${studiedToday ? 'today logged' : 'not studied today'}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (widget.onOpenStreak != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: semantic.textMuted,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (widget.onOpenProfile != null) ...[
                Builder(
                  builder: (context) {
                    final user =
                        widget.authService?.currentUser ?? AuthService.guestUser;
                    return PremiumSurfaceCard(
                      accentColor: semantic.darkChocolate,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      onTap: widget.onOpenProfile,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimaryContainer,
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Profile, voice speed & API settings',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.settings_outlined,
                            color: semantic.milkChocolate,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (widget.onOpenHistory != null) ...[
                PremiumSurfaceCard(
                  accentColor: semantic.caramel,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  onTap: widget.onOpenHistory,
                  child: Row(
                    children: [
                      AccentIconBadge(
                        icon: Icons.history_rounded,
                        color: semantic.caramel,
                        backgroundColor: semantic.violetContainer,
                        size: 40,
                        iconSize: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Conversation History',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              '${progress.conversationSessionsCount} saved voice/AI chats · ${progress.learnedWordsCount}/${dailyVocabularyWords.length} words learned · ${progress.practicedPhrasesCount} spoken drills',
                              style: theme.textTheme.bodySmall,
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
                const SizedBox(height: 12),
              ],
              _DashboardCard(
                title: 'Appearance',
                subtitle:
                    'Switch between light, dark, and system Material 3 themes.',
                icon: Icons.palette_outlined,
                accentColor: semantic.violet,
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto_outlined, size: 17),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_outlined, size: 17),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_outlined, size: 17),
                    ),
                  ],
                  selected: {widget.themeMode},
                  onSelectionChanged: (selection) {
                    widget.onThemeModeChanged(selection.first);
                  },
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: StatSummaryCard(
                      icon: Icons.task_alt_rounded,
                      label: 'Topics',
                      value: '${progress.completedTopicsCount}',
                      caption: 'of ${curriculumTopics.length}',
                      accentColor: semantic.royalBlue,
                      progressValue: topicRatio,
                      onTap: widget.onExploreTopics,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatSummaryCard(
                      icon: Icons.forum_outlined,
                      label: 'Phrases',
                      value: '${progress.learnedPhrasesCount}',
                      caption: 'learned',
                      accentColor: semantic.teal,
                      progressValue: phraseRatio,
                      onTap: () =>
                          _showPhraseFilter(ProgressPhraseFilter.learned),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatSummaryCard(
                      icon: Icons.bookmark_outline_rounded,
                      label: 'Saved',
                      value: '${progress.bookmarkedPhrasesCount}',
                      caption: 'bookmarks',
                      accentColor: semantic.coral,
                      progressValue: allCurriculumPhrases.isEmpty
                          ? 0
                          : progress.bookmarkedPhrasesCount /
                              allCurriculumPhrases.length,
                      onTap: () =>
                          _showPhraseFilter(ProgressPhraseFilter.bookmarked),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Completed Topics',
                subtitle:
                    '${completedTopics.length} of ${curriculumTopics.length} finished',
                accentColor: semantic.royalBlue,
              ),
              const SizedBox(height: 12),
              if (completedTopics.isEmpty)
                const _EmptyState(
                  icon: Icons.task_alt_outlined,
                  message:
                      'Mark a topic complete or finish a practice call to see it here.',
                )
              else
                for (final topic in completedTopics) ...[
                  Builder(
                    builder: (context) {
                      final category = categoryForTopic(topic);
                      final categoryKey = category?.categoryKey ?? '';
                      final accent = semantic.accentForCategory(categoryKey);
                      return PremiumSurfaceCard(
                        padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
                        accentColor: accent,
                        onTap: widget.onOpenTopic != null
                            ? () => widget.onOpenTopic!(topic)
                            : null,
                        child: Row(
                          children: [
                            AccentIconBadge(
                              icon: Icons.check_circle_rounded,
                              color: semantic.teal,
                              backgroundColor: semantic.successContainer,
                              size: 40,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    topic.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    categoryTitleFor(topic.categoryId),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.onOpenTopic != null)
                              Icon(
                                Icons.chevron_right_rounded,
                                color: semantic.textMuted,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 18),
              KeyedSubtree(
                key: _phraseBankKey,
                child: SectionHeader(
                  title: 'Phrase Bank',
                  subtitle: 'Review your learned and bookmarked expressions',
                  accentColor: semantic.teal,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    selected: _phraseFilter == ProgressPhraseFilter.learned,
                    showCheckmark: false,
                    backgroundColor: theme.colorScheme.surface,
                    selectedColor: semantic.successContainer,
                    side: BorderSide(
                      color: _phraseFilter == ProgressPhraseFilter.learned
                          ? semantic.teal.withValues(alpha: 0.45)
                          : semantic.cardBorder,
                    ),
                    avatar: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: _phraseFilter == ProgressPhraseFilter.learned
                          ? semantic.teal
                          : semantic.textMuted,
                    ),
                    onSelected: (_) => setState(
                      () => _phraseFilter = ProgressPhraseFilter.learned,
                    ),
                    label: Text(
                      'Learned (${progress.learnedPhrasesCount})',
                      style: TextStyle(
                        fontWeight:
                            _phraseFilter == ProgressPhraseFilter.learned
                                ? FontWeight.w700
                                : FontWeight.w600,
                        color: _phraseFilter == ProgressPhraseFilter.learned
                            ? semantic.teal
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  FilterChip(
                    selected: _phraseFilter == ProgressPhraseFilter.bookmarked,
                    showCheckmark: false,
                    backgroundColor: theme.colorScheme.surface,
                    selectedColor: semantic.coralContainer,
                    side: BorderSide(
                      color: _phraseFilter == ProgressPhraseFilter.bookmarked
                          ? semantic.coral.withValues(alpha: 0.45)
                          : semantic.cardBorder,
                    ),
                    avatar: Icon(
                      Icons.bookmark_outline_rounded,
                      size: 16,
                      color: _phraseFilter == ProgressPhraseFilter.bookmarked
                          ? semantic.coral
                          : semantic.textMuted,
                    ),
                    onSelected: (_) => setState(
                      () => _phraseFilter = ProgressPhraseFilter.bookmarked,
                    ),
                    label: Text(
                      'Bookmarked (${progress.bookmarkedPhrasesCount})',
                      style: TextStyle(
                        fontWeight:
                            _phraseFilter == ProgressPhraseFilter.bookmarked
                                ? FontWeight.w700
                                : FontWeight.w600,
                        color: _phraseFilter == ProgressPhraseFilter.bookmarked
                            ? semantic.coral
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (phrases.isEmpty)
                _EmptyState(
                  icon: Icons.forum_outlined,
                  message: _phraseFilter == ProgressPhraseFilter.learned
                      ? 'Open a topic and mark a phrase as learned to build your phrase bank.'
                      : 'Bookmark helpful expressions from any topic to review them here.',
                )
              else
                for (final phrase in phrases) ...[
                  Builder(
                    builder: (context) {
                      final isLearnedFilter =
                          _phraseFilter == ProgressPhraseFilter.learned;
                      final accent =
                          isLearnedFilter ? semantic.teal : semantic.coral;
                      final sourceTopic = findTopicById(phrase.topicId);
                      return PremiumSurfaceCard(
                        padding: const EdgeInsets.fromLTRB(20, 14, 10, 14),
                        accentColor: accent,
                        onTap: sourceTopic != null && widget.onOpenTopic != null
                            ? () => widget.onOpenTopic!(sourceTopic)
                            : null,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    phrase.phrase,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.38,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${sourceTopic?.title ?? 'Topic'} · ${phrase.meaning}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.textMuted,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: isLearnedFilter
                                  ? 'Remove from learned phrases'
                                  : 'Remove bookmark',
                              icon: Icon(
                                isLearnedFilter
                                    ? Icons.check_circle_rounded
                                    : Icons.bookmark_remove_outlined,
                                color: accent,
                                size: 20,
                              ),
                              onPressed: () => _removeFilteredPhrase(phrase),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 18),
              SectionHeader(
                title: 'Practice History',
                subtitle: '${progress.practiceHistory.length} recorded attempts',
                accentColor: semantic.violet,
              ),
              const SizedBox(height: 12),
              if (progress.practiceHistory.isEmpty)
                const _EmptyState(
                  icon: Icons.history_toggle_off_outlined,
                  message:
                      'Finish a call simulator session to save your first score.',
                )
              else
                for (final record in progress.practiceHistory) ...[
                  Builder(
                    builder: (context) {
                      final scoreAccent = semantic.accentForScore(record.score);
                      final topic = findTopicById(record.topicId);
                      return PremiumSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        onTap: topic != null &&
                                topic.hasPractice &&
                                widget.onStartSimulator != null
                            ? () => widget.onStartSimulator!(topic)
                            : null,
                        child: Row(
                          children: [
                            AnimatedProgressRing(
                              value: record.score,
                              size: 48,
                              strokeWidth: 4.5,
                              activeColor: scoreAccent,
                              trackColor: semantic.cardBorder,
                              center: Text(
                                '${(record.score * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: scoreAccent,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.topicTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${record.correctCount}/${record.totalCount} correct · ${_formatDate(record.completedAtIso)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (topic != null &&
                                topic.hasPractice &&
                                widget.onStartSimulator != null)
                              Icon(
                                Icons.replay_rounded,
                                size: 18,
                                color: scoreAccent,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 18),
              SectionHeader(
                title: 'Study Notes',
                subtitle: 'Personal takeaways saved across modules',
                accentColor: semantic.coral,
              ),
              const SizedBox(height: 12),
              if (notes.isEmpty)
                const _EmptyState(
                  icon: Icons.note_add_outlined,
                  message:
                      'Personal notes saved in topic details will appear here.',
                )
              else
                for (final entry in notes) ...[
                  Builder(
                    builder: (context) {
                      final noteTopic = findTopicById(entry.key);
                      return PremiumSurfaceCard(
                        padding: const EdgeInsets.fromLTRB(20, 15, 16, 15),
                        accentColor: semantic.violet,
                        onTap: noteTopic != null && widget.onOpenTopic != null
                            ? () => widget.onOpenTopic!(noteTopic)
                            : null,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    noteTopic?.title ?? entry.key,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    entry.value,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.46,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (noteTopic != null && widget.onOpenTopic != null)
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: semantic.violet,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 24),
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(16),
                backgroundColor:
                    semantic.coralContainer.withValues(alpha: 0.35),
                borderColor: semantic.coral.withValues(alpha: 0.25),
                showShadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manage Local Data',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: semantic.coral,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasLearnerData
                          ? 'Clear your completed topics, phrase bank, notes, and practice history. Your theme setting will be kept.'
                          : 'No saved learner records yet. Complete a topic, save a note, or finish a call to start tracking.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: hasLearnerData && !_isResetting
                            ? () => _confirmReset(context)
                            : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: semantic.coral,
                          backgroundColor: theme.colorScheme.surface,
                          side: BorderSide(
                            color: hasLearnerData
                                ? semantic.coral.withValues(alpha: 0.55)
                                : semantic.cardBorder,
                          ),
                        ),
                        icon: const Icon(Icons.restore_rounded, size: 18),
                        label: Text(
                          _isResetting ? 'Resetting...' : 'Reset Learning Record',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _formatDate(String iso) {
    final date = DateTime.tryParse(iso)?.toLocal();
    if (date == null) return iso;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day}/${date.month}/${date.year} $hour:$minute';
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentIconBadge(
                icon: icon,
                color: accentColor,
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
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (child != null) ...[
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: child),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.all(18),
      showShadow: false,
      backgroundColor: semantic.subtleSurface.withValues(alpha: 0.65),
      child: Row(
        children: [
          AccentIconBadge(
            icon: icon,
            color: semantic.textMuted,
            backgroundColor: Theme.of(context).colorScheme.surface,
            size: 38,
            iconSize: 19,
            borderRadius: 11,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: semantic.textMuted,
                height: 1.42,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryProgressRow extends StatelessWidget {
  const _SummaryProgressRow({
    required this.icon,
    required this.label,
    required this.valueText,
    required this.progress,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String valueText;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              valueText,
              style: theme.textTheme.labelMedium?.copyWith(
                color: semantic.textMuted,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        AnimatedGradientBar(
          value: progress,
          height: 6,
          colors: [color],
        ),
      ],
    );
  }
}
