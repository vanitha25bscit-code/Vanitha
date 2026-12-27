import 'package:material_ui/material_ui.dart';

import '../models/progress_models.dart';
import '../models/topic_models.dart';
import '../services/progress_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// Interactive turn-by-turn telephone call practice.
class CallSimulatorScreen extends StatefulWidget {
  const CallSimulatorScreen({
    super.key,
    required this.repository,
    required this.topic,
    this.exitLabel = 'Back to Practice',
  });

  final ProgressRepository repository;
  final ConversationTopic topic;
  final String exitLabel;

  @override
  State<CallSimulatorScreen> createState() => _CallSimulatorScreenState();
}

class _CallSimulatorScreenState extends State<CallSimulatorScreen> {
  int _promptIndex = 0;
  int? _selectedIndex;
  int _correctCount = 0;
  bool _finished = false;
  bool _recordSaved = false;
  bool _isAdvancing = false;

  PracticePrompt get _prompt => widget.topic.practicePrompts[_promptIndex];

  bool get _answered => _selectedIndex != null;

  bool get _isCorrect => _selectedIndex == _prompt.correctIndex;

  bool get _hasProgressInSession =>
      !_finished && (_promptIndex > 0 || _answered);

  void _selectAnswer(int index) {
    if (_answered || _isAdvancing) return;
    setState(() {
      _selectedIndex = index;
      if (index == _prompt.correctIndex) _correctCount++;
    });
  }

  Future<void> _nextPrompt() async {
    if (!_answered || _isAdvancing) return;
    if (_promptIndex + 1 < widget.topic.practicePrompts.length) {
      setState(() {
        _promptIndex++;
        _selectedIndex = null;
      });
      return;
    }
    await _finishCall();
  }

  Future<void> _finishCall() async {
    if (_recordSaved || _isAdvancing) return;
    setState(() {
      _isAdvancing = true;
      _recordSaved = true;
    });
    final total = widget.topic.practicePrompts.length;
    await widget.repository.savePracticeResult(
      PracticeRecord(
        topicId: widget.topic.id,
        topicTitle: widget.topic.title,
        correctCount: _correctCount,
        totalCount: total,
        completedAtIso: DateTime.now().toUtc().toIso8601String(),
      ),
      widget.topic.id,
    );
    if (!mounted) return;
    if (widget.repository.lastError != null) {
      setState(() {
        _isAdvancing = false;
        _recordSaved = false;
      });
      ScaffoldMessenger.maybeOf(context)
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: const Text('Could not save score. Please try again.'),
            duration: const Duration(milliseconds: 1800),
            behavior: SnackBarBehavior.floating,
            backgroundColor: context.semanticColors.coral,
          ),
        );
      return;
    }
    setState(() {
      _isAdvancing = false;
      _finished = true;
    });
  }

  Future<void> _confirmExitSession() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave practice call?'),
        content: const Text(
          'Your current session progress has not been finished yet and will not be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (shouldLeave == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _restart() {
    setState(() {
      _promptIndex = 0;
      _selectedIndex = null;
      _correctCount = 0;
      _finished = false;
      _recordSaved = false;
      _isAdvancing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final total = widget.topic.practicePrompts.length;
    final progressValue =
        (_promptIndex + (_answered ? 1 : 0)) / (total == 0 ? 1 : total);

    return PopScope(
      canPop: !_hasProgressInSession,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExitSession();
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Call Simulator'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
            child: AnimatedGradientBar(
              value: _finished ? 1 : progressValue,
              height: 5,
              borderRadius: 0,
              colors: [semantic.royalBlue, semantic.violet, semantic.teal],
            ),
          ),
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: semantic.pageBackgroundGradient,
        ),
        child: AppContentFrame(
          child: _finished
            ? _ResultView(
                topic: widget.topic,
                correctCount: _correctCount,
                totalCount: total,
                exitLabel: widget.exitLabel,
                onRestart: _restart,
                onExit: () => Navigator.of(context).pop(),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PremiumSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.topic.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Prompt ${_promptIndex + 1} of $total',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: semantic.textMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MetaPill(
                            icon: Icons.check_circle_outline_rounded,
                            label: '$_correctCount/$total',
                            backgroundColor: semantic.infoContainer,
                            foregroundColor: semantic.royalBlue,
                            borderColor:
                                semantic.royalBlue.withValues(alpha: 0.22),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideEntrance(
                      key: ValueKey('prompt_$_promptIndex'),
                      child: PremiumSurfaceCard(
                        accentColor: semantic.royalBlue,
                        padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AccentIconBadge(
                                  icon: Icons.record_voice_over_rounded,
                                  color: semantic.royalBlue,
                                  backgroundColor: semantic.infoContainer,
                                  size: 40,
                                  iconSize: 20,
                                  borderRadius: 12,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'CALLER',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: semantic.royalBlue,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.9,
                                  ),
                                ),
                                const Spacer(),
                                AcousticWaveGraphic(
                                  color: semantic.royalBlue,
                                  width: 44,
                                  height: 18,
                                  opacity: 0.55,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: semantic.callerBubble,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: semantic.callerBubbleBorder,
                                ),
                              ),
                              child: Text(
                                _prompt.callerLine,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  height: 1.44,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: semantic.violetContainer
                                    .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      semantic.violet.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.tips_and_updates_outlined,
                                    size: 16,
                                    color: semantic.violet,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _prompt.contextHint,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: 'Choose your reply',
                      accentColor: semantic.violet,
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0;
                        index < _prompt.options.length;
                        index++) ...[
                      _AnswerOption(
                        text: _prompt.options[index],
                        index: index,
                        answered: _answered,
                        isCorrect: index == _prompt.correctIndex,
                        isSelected: _selectedIndex == index,
                        onTap: () => _selectAnswer(index),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (_answered) ...[
                      const SizedBox(height: 8),
                      FadeSlideEntrance(
                        duration: const Duration(milliseconds: 280),
                        offsetY: 8,
                        child: _FeedbackCard(
                          isCorrect: _isCorrect,
                          explanation: _prompt.explanation,
                          correctAnswer: _prompt.correctAnswer,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isAdvancing ? null : _nextPrompt,
                          style: FilledButton.styleFrom(
                            backgroundColor: semantic.royalBlue,
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(
                            _promptIndex + 1 == total
                                ? Icons.flag_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            _isAdvancing
                                ? 'Saving...'
                                : _promptIndex + 1 == total
                                    ? 'Finish Call'
                                    : 'Next Prompt',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
        ),
      ),
    ),
    );
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.text,
    required this.index,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    required this.onTap,
  });

  final String text;
  final int index;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final showCorrect = answered && isCorrect;
    final showWrong = answered && isSelected && !isCorrect;
    final letter = String.fromCharCode(65 + index);

    Color background = colorScheme.surface;
    Color borderColor = semantic.cardBorder;
    Color badgeBg = semantic.subtleSurface;
    Color badgeFg = semantic.textMuted;
    Color textColor = colorScheme.onSurface;
    IconData? statusIcon;

    if (showCorrect) {
      background = semantic.successContainer;
      borderColor = semantic.teal.withValues(alpha: 0.55);
      badgeBg = semantic.teal;
      badgeFg = Colors.white;
      statusIcon = Icons.check_circle_rounded;
    } else if (showWrong) {
      background = colorScheme.errorContainer;
      borderColor = semantic.coral.withValues(alpha: 0.55);
      badgeBg = semantic.coral;
      badgeFg = Colors.white;
      statusIcon = Icons.cancel_rounded;
    } else if (answered) {
      textColor = semantic.textMuted;
      borderColor = semantic.cardBorder.withValues(alpha: 0.65);
    } else if (isSelected) {
      background = colorScheme.primaryContainer;
      borderColor = colorScheme.primary;
      badgeBg = colorScheme.primary;
      badgeFg = colorScheme.onPrimary;
    }

    return PremiumSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      borderRadius: 16,
      backgroundColor: background,
      borderColor: borderColor,
      showShadow: !answered,
      onTap: answered ? null : onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: statusIcon != null
                ? Icon(statusIcon, size: 17, color: badgeFg)
                : Text(
                    letter,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  height: 1.42,
                  fontWeight:
                      showCorrect || showWrong ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.isCorrect,
    required this.explanation,
    required this.correctAnswer,
  });

  final bool isCorrect;
  final String explanation;
  final String correctAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final background =
        isCorrect ? semantic.successContainer : colorScheme.errorContainer;
    final foreground = isCorrect ? semantic.teal : semantic.coral;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      backgroundColor: background,
      borderColor: foreground.withValues(alpha: 0.35),
      accentColor: foreground,
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: foreground,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? 'Well chosen' : 'Better reply',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.46,
              color: colorScheme.onSurface,
            ),
          ),
          if (!isCorrect) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                'Best answer: $correctAnswer',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.38,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.topic,
    required this.correctCount,
    required this.totalCount,
    required this.exitLabel,
    required this.onRestart,
    required this.onExit,
  });

  final ConversationTopic topic;
  final int correctCount;
  final int totalCount;
  final String exitLabel;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final score = totalCount == 0 ? 0.0 : correctCount / totalCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      children: [
        FadeSlideEntrance(
          child: GradientHeroBanner(
            gradient: semantic.practiceGradient,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Column(
              children: [
                const HeroBadgePill(
                  icon: Icons.task_alt_rounded,
                  label: 'SIMULATION SUMMARY',
                ),
                const SizedBox(height: 22),
                AnimatedProgressRing(
                  value: score,
                  size: 136,
                  strokeWidth: 10,
                  activeColor: Colors.white,
                  trackColor: Colors.white.withValues(alpha: 0.2),
                  gradientColors: [
                    Colors.white,
                    const Color(0xFF7BE7DC),
                    Colors.white,
                  ],
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(score * 100).round()}%',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'score',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Call Complete',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  topic.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$correctCount of $totalCount replies correct',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                const HeroBadgePill(
                  icon: Icons.offline_pin_rounded,
                  label: 'SCORE SAVED OFFLINE · TOPIC COMPLETED',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onRestart,
            style: FilledButton.styleFrom(
              backgroundColor: semantic.royalBlue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: const Text('Practice Again'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onExit,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(exitLabel),
          ),
        ),
      ],
    );
  }
}
