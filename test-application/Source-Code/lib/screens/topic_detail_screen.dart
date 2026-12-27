import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../models/topic_models.dart';
import '../services/progress_repository.dart';
import '../theme/app_theme.dart';
import '../services/voice_service.dart';
import '../widgets/design_elements.dart';
import '../widgets/phrase_tile.dart';
import 'call_simulator_screen.dart';
import 'speaking_practice_screen.dart';

/// Topic guidance, example dialogue, phrase bank, and notes.
class TopicDetailScreen extends StatefulWidget {
  const TopicDetailScreen({
    super.key,
    required this.repository,
    required this.topic,
    this.ttsController,
  });

  final ProgressRepository repository;
  final ConversationTopic topic;
  final TtsController? ttsController;

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  late final TextEditingController _noteController;
  bool _isTogglingComplete = false;
  bool _isSavingNote = false;
  bool _isOpeningSimulator = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(
      text: widget.repository.state.noteFor(widget.topic.id),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _hasUnsavedChanges =>
      _noteController.text.trim() !=
      widget.repository.state.noteFor(widget.topic.id).trim();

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

  Future<void> _toggleCompleted() async {
    if (_isTogglingComplete) return;
    setState(() => _isTogglingComplete = true);
    try {
      final wasCompleted =
          widget.repository.state.isTopicCompleted(widget.topic.id);
      await widget.repository.toggleTopicCompleted(widget.topic.id);
      if (widget.repository.lastError != null) {
        _showFeedback('Could not update topic status.', isError: true);
      } else {
        _showFeedback(
          wasCompleted
              ? 'Topic marked as not completed'
              : 'Topic marked complete',
        );
      }
    } finally {
      if (mounted) setState(() => _isTogglingComplete = false);
    }
  }

  Future<void> _togglePhraseLearned(PhraseItem phrase) async {
    final wasLearned = widget.repository.state.isPhraseLearned(phrase.id);
    await widget.repository.togglePhraseLearned(phrase.id);
    if (widget.repository.lastError != null) {
      _showFeedback('Could not update phrase status.', isError: true);
    } else {
      _showFeedback(
        wasLearned ? 'Removed from learned phrases' : 'Marked phrase as learned',
      );
    }
  }

  Future<void> _togglePhraseBookmarked(PhraseItem phrase) async {
    final wasBookmarked = widget.repository.state.isPhraseBookmarked(phrase.id);
    await widget.repository.togglePhraseBookmarked(phrase.id);
    if (widget.repository.lastError != null) {
      _showFeedback('Could not update bookmark.', isError: true);
    } else {
      _showFeedback(wasBookmarked ? 'Bookmark removed' : 'Phrase bookmarked');
    }
  }

  Future<void> _saveNote() async {
    if (_isSavingNote || !_hasUnsavedChanges) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSavingNote = true);
    try {
      final trimmed = _noteController.text.trim();
      await widget.repository.saveTopicNote(
        widget.topic.id,
        _noteController.text,
      );
      if (widget.repository.lastError != null) {
        _showFeedback('Could not save note on this device.', isError: true);
      } else {
        _showFeedback(
          trimmed.isEmpty ? 'Study note removed' : 'Study note saved offline',
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingNote = false);
    }
  }

  void _clearNote() {
    final hadSavedNote = widget.repository.state.noteFor(widget.topic.id).isNotEmpty;
    _noteController.clear();
    setState(() {});
    if (hadSavedNote) {
      _showFeedback('Draft cleared — tap Save Note to remove saved note');
    }
  }

  Future<void> _openSimulator() async {
    if (_isOpeningSimulator || !widget.topic.hasPractice || !mounted) return;
    _isOpeningSimulator = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CallSimulatorScreen(
            repository: widget.repository,
            topic: widget.topic,
            exitLabel: 'Back to Topic',
          ),
        ),
      );
    } finally {
      _isOpeningSimulator = false;
    }
  }

  Future<void> _confirmDiscardNote() async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unsaved study note'),
        content: const Text(
          'You have unsaved changes in your personal study note. What would you like to do?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('stay'),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('discard'),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop('save'),
            child: const Text('Save & leave'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'discard') {
      Navigator.of(context).pop();
    } else if (action == 'save') {
      await _saveNote();
      if (mounted && widget.repository.lastError == null) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final semantic = context.semanticColors;
        final progress = widget.repository.state;
        final isCompleted = progress.isTopicCompleted(widget.topic.id);
        final category = categoryForTopic(widget.topic);
        final categoryKey = category?.categoryKey ?? '';
        final categoryAccent = semantic.accentForCategory(categoryKey);
        final savedNote = progress.noteFor(widget.topic.id);

        return PopScope(
          canPop: !_hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmDiscardNote();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                widget.topic.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  height: 1,
                  color: semantic.cardBorder.withValues(alpha: 0.7),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: IconButton(
                    tooltip: isCompleted
                        ? 'Mark as not completed'
                        : 'Mark topic complete',
                    icon: Icon(
                      isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      color: isCompleted ? semantic.teal : colorScheme.onSurface,
                    ),
                    onPressed: _isTogglingComplete ? null : _toggleCompleted,
                  ),
                ),
              ],
            ),
            body: DecoratedBox(
              decoration: BoxDecoration(
                gradient: semantic.pageBackgroundGradient,
              ),
              child: AppContentFrame(
                child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideEntrance(
                      child: GradientHeroBanner(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            semantic.deepPurple,
                            categoryAccent,
                            semantic.violet,
                          ],
                        ),
                        padding: const EdgeInsets.all(22),
                        borderRadius: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                HeroBadgePill(
                                  icon: iconForCategory(categoryKey),
                                  label: (category?.title ?? 'Telephone Practice')
                                      .toUpperCase(),
                                ),
                                HeroBadgePill(
                                  label: widget.topic.difficulty.toUpperCase(),
                                ),
                                if (isCompleted)
                                  const HeroBadgePill(
                                    icon: Icons.task_alt_rounded,
                                    label: 'COMPLETED',
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              widget.topic.overview,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: Colors.white.withValues(alpha: 0.94),
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed:
                                    _isTogglingComplete ? null : _toggleCompleted,
                                style: FilledButton.styleFrom(
                                  backgroundColor: isCompleted
                                      ? Colors.white.withValues(alpha: 0.16)
                                      : Colors.white,
                                  foregroundColor: isCompleted
                                      ? Colors.white
                                      : semantic.deepPurple,
                                  side: isCompleted
                                      ? BorderSide(
                                          color: Colors.white
                                              .withValues(alpha: 0.4),
                                        )
                                      : BorderSide.none,
                                ),
                                icon: Icon(
                                  isCompleted
                                      ? Icons.undo_rounded
                                      : Icons.task_alt_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  isCompleted
                                      ? 'Mark as not completed'
                                      : 'Mark topic complete',
                                ),
                              ),
                            ),
                            if (widget.topic.hasPractice) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _openSimulator,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.1),
                                    side: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.42),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.phone_in_talk_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Practice This Topic'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  _SectionCard(
                    title: 'Etiquette Guidance',
                    subtitle: 'Small habits that make every phone call clearer.',
                    icon: Icons.verified_outlined,
                    accentColor: semantic.royalBlue,
                    children: [
                      for (var i = 0;
                          i < widget.topic.guidanceTips.length;
                          i++) ...[
                        _GuidanceRow(
                          number: '0${i + 1}',
                          text: widget.topic.guidanceTips[i],
                          accentColor: semantic.royalBlue,
                        ),
                        if (i != widget.topic.guidanceTips.length - 1)
                          const SizedBox(height: 12),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SectionCard(
                    title: 'Example Call',
                    subtitle:
                        'Read the exchange and notice the coaching note under each turn.',
                    icon: Icons.forum_outlined,
                    accentColor: semantic.teal,
                    children: [
                      for (final turn in widget.topic.exampleDialogue) ...[
                        _DialogueBubble(
                          speaker: turn.speaker,
                          text: turn.text,
                          coachingNote: turn.coachingNote,
                          isCaller: turn.speaker != 'You',
                        ),
                        if (turn != widget.topic.exampleDialogue.last)
                          const SizedBox(height: 16),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SectionCard(
                    title: 'Interactive Phrase Bank',
                    subtitle:
                        'Mark phrases as learned or bookmark them for later review.',
                    icon: Icons.bookmarks_outlined,
                    accentColor: semantic.violet,
                    children: [
                      for (final phrase in widget.topic.keyPhrases) ...[
                        PhraseTile(
                          key: ValueKey(phrase.id),
                          phrase: phrase,
                          isLearned: progress.isPhraseLearned(phrase.id),
                          isBookmarked: progress.isPhraseBookmarked(phrase.id),
                          onToggleLearned: () => _togglePhraseLearned(phrase),
                          onToggleBookmarked: () =>
                              _togglePhraseBookmarked(phrase),
                          onListen: widget.ttsController != null
                              ? () => widget.ttsController!.speak(
                                    phrase.phrase,
                                    id: 'topic_${phrase.id}',
                                    rate: progress.speechRate,
                                  )
                              : null,
                          onPracticeSpeaking: widget.ttsController != null
                              ? () {
                                  final targets = widget.topic.keyPhrases
                                      .map(
                                        (p) => SpeakingTarget(
                                          id: p.id,
                                          text: p.phrase,
                                          contextLabel: widget.topic.title,
                                          meaning: p.meaning,
                                        ),
                                      )
                                      .toList();
                                  final startIndex =
                                      widget.topic.keyPhrases.indexOf(phrase);
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => SpeakingPracticeScreen(
                                        repository: widget.repository,
                                        ttsController: widget.ttsController!,
                                        targets: targets,
                                        initialIndex:
                                            startIndex < 0 ? 0 : startIndex,
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                        if (phrase != widget.topic.keyPhrases.last)
                          const SizedBox(height: 12),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SectionCard(
                    title: 'Personal Study Notes',
                    subtitle: 'Saved offline with the rest of your progress.',
                    icon: Icons.edit_note_rounded,
                    accentColor: semantic.coral,
                    children: [
                      TextField(
                        controller: _noteController,
                        maxLines: 5,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor:
                              semantic.subtleSurface.withValues(alpha: 0.7),
                          hintText:
                              'Write what you want to remember from this topic...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (savedNote.isNotEmpty) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: MetaPill(
                            icon: Icons.offline_pin_rounded,
                            label: 'Saved on device',
                            backgroundColor: semantic.successContainer,
                            foregroundColor: semantic.teal,
                            borderColor: semantic.teal.withValues(alpha: 0.22),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed:
                                _noteController.text.isEmpty ? null : _clearNote,
                            child: const Text('Clear'),
                          ),
                          FilledButton.icon(
                            key: const ValueKey('save_note_button'),
                            onPressed:
                                _hasUnsavedChanges && !_isSavingNote
                                    ? _saveNote
                                    : null,
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: Text(_isSavingNote ? 'Saving...' : 'Save Note'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ],
                ),
              ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccentIconBadge(
                icon: icon,
                color: accentColor,
                size: 38,
                iconSize: 19,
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
                    const SizedBox(height: 2),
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
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _GuidanceRow extends StatelessWidget {
  const _GuidanceRow({
    required this.number,
    required this.text,
    required this.accentColor,
  });

  final String number;
  final String text;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: semantic.subtleSurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: semantic.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: accentColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({
    required this.speaker,
    required this.text,
    required this.coachingNote,
    required this.isCaller,
  });

  final String speaker;
  final String text;
  final String coachingNote;
  final bool isCaller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final accent = isCaller ? semantic.royalBlue : semantic.teal;
    final bubbleBg = isCaller ? semantic.callerBubble : semantic.learnerBubble;
    final bubbleBorder =
        isCaller ? semantic.callerBubbleBorder : semantic.learnerBubbleBorder;

    return Padding(
      padding: EdgeInsets.only(
        left: isCaller ? 0 : 20,
        right: isCaller ? 20 : 0,
      ),
      child: Column(
        crossAxisAlignment:
            isCaller ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCaller) ...[
                Icon(Icons.phone_in_talk_rounded, size: 12, color: accent),
                const SizedBox(width: 5),
              ],
              Text(
                speaker.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              if (!isCaller) ...[
                const SizedBox(width: 5),
                Icon(Icons.record_voice_over_rounded, size: 12, color: accent),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bubbleBg,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isCaller ? 4 : 16),
                topRight: Radius.circular(isCaller ? 16 : 4),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16),
              ),
              border: Border.all(color: bubbleBorder),
            ),
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.46,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.tips_and_updates_outlined,
                size: 13.5,
                color: semantic.violet,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  coachingNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.textMuted,
                    fontStyle: FontStyle.italic,
                    height: 1.38,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
