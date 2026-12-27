import 'package:material_ui/material_ui.dart';

import '../data/writing_data.dart';
import '../services/grammar_checker_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../services/writing_coach_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// Offline guided writing practice with grammar correction, key-detail checks,
/// a model answer, and saved best scores.
class WritingPracticeScreen extends StatefulWidget {
  const WritingPracticeScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<WritingPracticeScreen> createState() => _WritingPracticeScreenState();
}

class _WritingPracticeScreenState extends State<WritingPracticeScreen> {
  final TextEditingController _controller = TextEditingController();
  int _selectedIndex = 0;
  WritingFeedback? _feedback;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!mounted) return;
    setState(() {
      _feedback = null;
    });
  }

  int get _wordCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
  }

  void _selectExercise(int index) {
    if (_selectedIndex == index) return;
    FocusScope.of(context).unfocus();
    _controller.clear();
    setState(() {
      _selectedIndex = index;
      _feedback = null;
    });
  }

  void _clearWriting() {
    FocusScope.of(context).unfocus();
    _controller.clear();
    setState(() {
      _feedback = null;
    });
  }

  Future<void> _checkWriting() async {
    FocusScope.of(context).unfocus();
    final exercise = writingExercises[_selectedIndex];
    final text = _controller.text.trim();
    final feedback = WritingCoachService.evaluate(
      exercise: exercise,
      text: text,
    );
    setState(() {
      _feedback = feedback;
    });
    if (text.isNotEmpty) {
      await widget.repository.saveWritingScore(
        exercise.id,
        feedback.scorePercent,
      );
    }
  }

  void _togglePlayback({required String id, required String text}) {
    if (widget.ttsController.isActive(id)) {
      widget.ttsController.stop();
      return;
    }
    widget.ttsController.speak(
      text,
      id: id,
      rate: widget.repository.state.speechRate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Writing Practice'),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.repository,
          widget.ttsController,
        ]),
        builder: (context, _) {
          final theme = Theme.of(context);
          final semantic = context.semanticColors;
          final progress = widget.repository.state;
          final exercise = writingExercises[_selectedIndex];
          final feedback = _feedback;
          final bestScore = progress.writingScoreFor(exercise.id);
          final correctedId = 'writing_corrected_${exercise.id}';
          final sampleId = 'writing_sample_${exercise.id}';

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Text(
                'Practice real-life English writing for calls, emails, and interviews. Check your message for grammar, key details, and length.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: semantic.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              SectionHeader(
                title: 'Choose a Writing Task',
                subtitle:
                    '${progress.completedWritingCount} of ${writingExercises.length} tasks have a saved score.',
                accentColor: semantic.caramel,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < writingExercises.length; i++)
                    _TaskChip(
                      key: ValueKey('writing_task_${writingExercises[i].id}'),
                      exercise: writingExercises[i],
                      selected: i == _selectedIndex,
                      bestScore:
                          progress.writingScoreFor(writingExercises[i].id),
                      accentColor: semantic.caramel,
                      onTap: () => _selectExercise(i),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              PremiumSurfaceCard(
                key: const ValueKey('writing_prompt_card'),
                accentColor: semantic.caramel,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        MetaPill(
                          icon: Icons.edit_note_rounded,
                          label: exercise.category,
                          foregroundColor: semantic.caramel,
                          backgroundColor:
                              semantic.caramel.withValues(alpha: 0.12),
                        ),
                        const SizedBox(width: 8),
                        MetaPill(
                          icon: Icons.signal_cellular_alt_rounded,
                          label: exercise.level,
                        ),
                        const Spacer(),
                        if (bestScore > 0)
                          MetaPill(
                            icon: Icons.emoji_events_outlined,
                            label: 'Best $bestScore%',
                            foregroundColor: semantic.teal,
                            backgroundColor:
                                semantic.teal.withValues(alpha: 0.12),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      exercise.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      exercise.scenario,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 19,
                          color: semantic.teal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            exercise.instruction,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: semantic.textMuted,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'INCLUDE THESE IDEAS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: semantic.textMuted,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.65,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final phrase in exercise.keyPhrases)
                          MetaPill(
                            icon: Icons.check_circle_outline_rounded,
                            label: phrase,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PremiumSurfaceCard(
                key: const ValueKey('writing_input_card'),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Your Writing',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const ValueKey('writing_input_field'),
                      controller: _controller,
                      minLines: 5,
                      maxLines: 9,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Write your answer here...',
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      '$_wordCount words · Suggested ${exercise.minWords}+ words',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('writing_check_button'),
                            onPressed: _checkWriting,
                            icon: const Icon(Icons.spellcheck_rounded, size: 18),
                            label: const Text('Check Writing'),
                          ),
                        ),
                        if (_controller.text.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          OutlinedButton(
                            key: const ValueKey('writing_clear_button'),
                            onPressed: _clearWriting,
                            child: const Text('Clear'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (feedback != null) ...[
                const SizedBox(height: 16),
                _FeedbackSummaryCard(
                  feedback: feedback,
                  exercise: exercise,
                ),
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Key Details',
                  subtitle: feedback.missingKeyPhrases.isEmpty
                      ? 'You covered every key idea for this task.'
                      : 'Add the missing ideas to make your message complete.',
                  accentColor: semantic.teal,
                ),
                const SizedBox(height: 10),
                PremiumSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (var i = 0; i < exercise.keyPhrases.length; i++) ...[
                        if (i > 0) const Divider(height: 18),
                        _KeyDetailRow(
                          key: ValueKey(
                            'writing_key_check_${exercise.id}_$i',
                          ),
                          phrase: exercise.keyPhrases[i],
                          matched: feedback.matchedKeyPhrases
                              .contains(exercise.keyPhrases[i]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Feedback & Tips',
                  accentColor: semantic.caramel,
                ),
                const SizedBox(height: 10),
                PremiumSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final suggestion in feedback.suggestions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 18,
                                color: semantic.caramel,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  suggestion,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 18),
                      Text(
                        'WRITING TIPS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.textMuted,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.65,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final tip in exercise.tips)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.arrow_right_rounded,
                                size: 19,
                                color: semantic.teal,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: semantic.textMuted,
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (feedback.hasGrammarIssues) ...[
                  const SizedBox(height: 16),
                  SectionHeader(
                    title:
                        'Grammar Corrections (${feedback.grammarResult.issues.length})',
                    subtitle: 'Review these small fixes to improve your score.',
                    accentColor: semantic.coral,
                  ),
                  const SizedBox(height: 10),
                  PremiumSurfaceCard(
                    key: const ValueKey('writing_grammar_card'),
                    accentColor: semantic.coral,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CORRECTED VERSION',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.coral,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.65,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          feedback.grammarResult.correctedText,
                          key: const ValueKey('writing_corrected_text'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const ValueKey(
                            'writing_listen_corrected_button',
                          ),
                          onPressed: () => _togglePlayback(
                            id: correctedId,
                            text: feedback.grammarResult.correctedText,
                          ),
                          icon: Icon(
                            widget.ttsController.isActive(correctedId)
                                ? Icons.stop_rounded
                                : Icons.volume_up_rounded,
                            size: 18,
                          ),
                          label: Text(
                            widget.ttsController.isActive(correctedId)
                                ? 'Stop Audio'
                                : 'Listen to Corrected Version',
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0;
                            i < feedback.grammarResult.issues.length;
                            i++) ...[
                          if (i > 0) const Divider(height: 18),
                          _WritingIssueRow(
                            issue: feedback.grammarResult.issues[i],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Model Answer',
                  subtitle: 'Compare your message with this example.',
                  accentColor: semantic.teal,
                ),
                const SizedBox(height: 10),
                PremiumSurfaceCard(
                  key: const ValueKey('writing_sample_card'),
                  accentColor: semantic.teal,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXAMPLE RESPONSE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.teal,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.65,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        exercise.sampleAnswer,
                        key: const ValueKey('writing_sample_answer_text'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const ValueKey('writing_listen_sample_button'),
                        onPressed: () => _togglePlayback(
                          id: sampleId,
                          text: exercise.sampleAnswer,
                        ),
                        icon: Icon(
                          widget.ttsController.isActive(sampleId)
                              ? Icons.stop_rounded
                              : Icons.volume_up_rounded,
                          size: 18,
                        ),
                        label: Text(
                          widget.ttsController.isActive(sampleId)
                              ? 'Stop Audio'
                              : 'Listen to Model Answer',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TaskChip extends StatelessWidget {
  const _TaskChip({
    super.key,
    required this.exercise,
    required this.selected,
    required this.bestScore,
    required this.accentColor,
    required this.onTap,
  });

  final WritingExercise exercise;
  final bool selected;
  final int bestScore;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final radius = BorderRadius.circular(14);

    return Material(
      color: selected
          ? accentColor.withValues(alpha: 0.12)
          : theme.colorScheme.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? accentColor : semantic.cardBorder,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? Icons.edit_note_rounded : Icons.edit_outlined,
                size: 17,
                color: selected ? accentColor : semantic.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                exercise.title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? accentColor
                      : theme.colorScheme.onSurface,
                ),
              ),
              if (bestScore > 0) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.teal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$bestScore%',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: semantic.teal,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackSummaryCard extends StatelessWidget {
  const _FeedbackSummaryCard({
    required this.feedback,
    required this.exercise,
  });

  final WritingFeedback feedback;
  final WritingExercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final accent = feedback.isStrong
        ? semantic.teal
        : feedback.scorePercent >= 40
            ? semantic.caramel
            : semantic.coral;

    return PremiumSurfaceCard(
      key: const ValueKey('writing_feedback_card'),
      accentColor: accent,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          AnimatedProgressRing(
            value: feedback.scorePercent / 100,
            size: 78,
            strokeWidth: 7,
            activeColor: accent,
            trackColor: semantic.cardBorder.withValues(alpha: 0.7),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${feedback.scorePercent}',
                  key: const ValueKey('writing_score_text'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                    height: 1,
                  ),
                ),
                Text(
                  '/100',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: semantic.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      feedback.isStrong
                          ? Icons.emoji_events_rounded
                          : Icons.rate_review_outlined,
                      size: 19,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        feedback.isStrong
                            ? 'Strong Writing'
                            : 'Writing Feedback',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  feedback.summary,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.textMuted,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    MetaPill(
                      icon: Icons.notes_rounded,
                      label: '${feedback.wordCount} words',
                    ),
                    MetaPill(
                      icon: Icons.segment_rounded,
                      label:
                          '${feedback.sentenceCount} sentence${feedback.sentenceCount == 1 ? '' : 's'}',
                    ),
                    MetaPill(
                      icon: Icons.checklist_rounded,
                      label:
                          '${feedback.matchedKeyPhrases.length}/${exercise.keyPhrases.length} key ideas',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyDetailRow extends StatelessWidget {
  const _KeyDetailRow({
    super.key,
    required this.phrase,
    required this.matched,
  });

  final String phrase;
  final bool matched;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Row(
      children: [
        Icon(
          matched
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 20,
          color: matched ? semantic.teal : semantic.textMuted,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '"$phrase"',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: matched
                  ? theme.colorScheme.onSurface
                  : semantic.textMuted,
            ),
          ),
        ),
        const SizedBox(width: 8),
        MetaPill(
          label: matched ? 'Included' : 'Add this',
          foregroundColor: matched ? semantic.teal : semantic.coral,
          backgroundColor:
              (matched ? semantic.teal : semantic.coral).withValues(alpha: 0.1),
        ),
      ],
    );
  }
}

class _WritingIssueRow extends StatelessWidget {
  const _WritingIssueRow({required this.issue});

  final GrammarIssue issue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              issue.original,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: semantic.coral,
                decoration: TextDecoration.lineThrough,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 15,
              color: semantic.textMuted,
            ),
            Text(
              issue.suggestion,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: semantic.teal,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          issue.explanation,
          style: theme.textTheme.bodySmall?.copyWith(
            color: semantic.textMuted,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
