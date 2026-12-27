import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

@immutable
class SpeakingTarget {
  const SpeakingTarget({
    required this.id,
    required this.text,
    required this.contextLabel,
    this.meaning,
  });

  final String id;
  final String text;
  final String contextLabel;
  final String? meaning;
}

/// Interactive Pronunciation & Speaking Practice screen with real TTS
/// (Play / Pause / Stop + speed selector), microphone STT, honest word-match
/// feedback, Retry button, and offline progress recording.
class SpeakingPracticeScreen extends StatefulWidget {
  const SpeakingPracticeScreen({
    super.key,
    required this.repository,
    required this.ttsController,
    required this.targets,
    this.initialIndex = 0,
  });

  final ProgressRepository repository;
  final TtsController ttsController;
  final List<SpeakingTarget> targets;
  final int initialIndex;

  @override
  State<SpeakingPracticeScreen> createState() => _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState extends State<SpeakingPracticeScreen> {
  final SpeechController _speech = SpeechController();
  late int _currentIndex;
  late double _rate;
  PhraseMatchResult? _matchResult;
  SpeakingTarget? _customTarget;

  SpeakingTarget get _target => _customTarget ?? widget.targets[_currentIndex];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.targets.length - 1);
    _rate = widget.repository.state.speechRate;
    _speech.addListener(_handleSpeechUpdate);
  }

  void _handleSpeechUpdate() {
    if (!mounted) return;
    if (_speech.recognizedText.isNotEmpty) {
      _matchResult = PhraseMatcher.compare(
        targetPhrase: _target.text,
        spokenText: _speech.recognizedText,
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    _speech.removeListener(_handleSpeechUpdate);
    _speech.dispose();
    super.dispose();
  }

  Future<void> _startSpeaking() async {
    await widget.ttsController.stop();
    _matchResult = null;
    await _speech.startListening(
      onFinalResult: (finalText) async {
        final result = PhraseMatcher.compare(
          targetPhrase: _target.text,
          spokenText: finalText,
        );
        if (mounted) {
          setState(() => _matchResult = result);
        }
        await widget.repository.markPhrasePracticed(_target.id);
      },
    );
  }

  void _retry() {
    _speech.cancelListening();
    _speech.clearTranscript();
    setState(() => _matchResult = null);
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.targets.length) return;
    widget.ttsController.stop();
    _speech.cancelListening();
    _speech.clearTranscript();
    setState(() {
      _customTarget = null;
      _currentIndex = index;
      _matchResult = null;
    });
  }

  Future<void> _showCustomPhraseDialog() async {
    final controller = TextEditingController(text: _customTarget?.text ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Check Custom Phrase'),
        content: TextField(
          key: const ValueKey('pronunciation_custom_input'),
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Type any English word or sentence to practice...',
          ),
        ),
        actions: [
          if (_customTarget != null)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('__RESET__'),
              child: const Text('Use Built-in'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('pronunciation_custom_save'),
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.of(dialogContext).pop(text);
            },
            child: const Text('Practice'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || result == null) return;
    _speech.cancelListening();
    _speech.clearTranscript();
    await widget.ttsController.stop();
    setState(() {
      _matchResult = null;
      if (result == '__RESET__') {
        _customTarget = null;
      } else {
        _customTarget = SpeakingTarget(
          id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
          text: result,
          contextLabel: 'Custom Phrase',
          meaning: 'Listen at your preferred speed, then repeat aloud.',
        );
      }
    });
  }

  Future<void> _setRate(double rate) async {
    setState(() => _rate = rate);
    await widget.ttsController.setSpeechRate(rate);
    await widget.repository.setSpeechRate(rate);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.ttsController, widget.repository]),
      builder: (context, _) {
        final isPracticed =
            widget.repository.state.isPhrasePracticed(_target.id);
        final isPlaying = widget.ttsController.isSpeaking;
        final isPaused = widget.ttsController.isPaused;
        final isLoading = widget.ttsController.isLoading;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Speaking & Pronunciation'),
            actions: [
              IconButton(
                key: const ValueKey('pronunciation_custom_button'),
                tooltip: 'Check a custom phrase',
                onPressed: _showCustomPhraseDialog,
                icon: const Icon(Icons.edit_note_rounded),
              ),
              const SizedBox(width: 4),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(5),
              child: AnimatedGradientBar(
                value: (_currentIndex + 1) / widget.targets.length,
                height: 4,
                borderRadius: 0,
                colors: [
                  semantic.darkChocolate,
                  semantic.milkChocolate,
                  semantic.caramel,
                ],
              ),
            ),
          ),
          body: DecoratedBox(
            decoration: BoxDecoration(gradient: semantic.pageBackgroundGradient),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // Counter + navigation strip
                Row(
                  children: [
                    MetaPill(
                      icon: Icons.record_voice_over_rounded,
                      label:
                          'Phrase ${_currentIndex + 1} of ${widget.targets.length}',
                      backgroundColor: semantic.infoContainer,
                      foregroundColor: semantic.milkChocolate,
                    ),
                    const Spacer(),
                    if (isPracticed)
                      MetaPill(
                        icon: Icons.check_circle_rounded,
                        label: 'Practiced',
                        backgroundColor: semantic.successContainer,
                        foregroundColor: semantic.teal,
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Target phrase card
                GradientHeroBanner(
                  gradient: semantic.practiceGradient,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroBadgePill(
                        icon: Icons.menu_book_rounded,
                        label: _target.contextLabel.toUpperCase(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '"${_target.text}"',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.32,
                        ),
                      ),
                      if (_target.meaning != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _target.meaning!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Text-to-Speech listening controls
                PremiumSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: '1. Listen First',
                        subtitle: 'Hear the phrase clearly before speaking',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            key: const ValueKey('speaking_play_button'),
                            onPressed: isLoading
                                ? null
                                : () => widget.ttsController.speak(
                                      _target.text,
                                      id: 'speak_${_target.id}',
                                      rate: _rate,
                                    ),
                            icon: Icon(
                              isLoading
                                  ? Icons.hourglass_top_rounded
                                  : isPlaying
                                      ? Icons.replay_rounded
                                      : Icons.play_arrow_rounded,
                              size: 19,
                            ),
                            label: Text(
                              isLoading
                                  ? 'Loading...'
                                  : isPlaying
                                      ? 'Replay'
                                      : 'Play Audio',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: isPlaying
                                ? widget.ttsController.pause
                                : null,
                            icon: Icon(
                              isPaused
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.pause_rounded,
                              size: 19,
                            ),
                            label: const Text('Pause'),
                          ),
                          OutlinedButton.icon(
                            onPressed: (isPlaying || isPaused || isLoading)
                                ? widget.ttsController.stop
                                : null,
                            icon: const Icon(Icons.stop_rounded, size: 19),
                            label: const Text('Stop'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Speed:',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(width: 8),
                          for (final option in const [
                            ('Slow', 0.34),
                            ('Normal', 0.48),
                            ('Clear+', 0.58),
                          ]) ...[
                            ChoiceChip(
                              label: Text(option.$1),
                              selected: (_rate - option.$2).abs() < 0.04,
                              onSelected: (_) => _setRate(option.$2),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                      if (widget.ttsController.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.ttsController.errorMessage!,
                          style: TextStyle(
                            color: semantic.coral,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Microphone Speaking Practice
                PremiumSurfaceCard(
                  accentColor: _speech.isListening
                      ? semantic.coral
                      : semantic.milkChocolate,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        title: '2. Speak the Phrase',
                        subtitle:
                            'Tap the microphone and read aloud in a calm, steady voice',
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: GestureDetector(
                          key: const ValueKey('speaking_mic_button'),
                          onTap: _speech.isListening
                              ? _speech.stopListening
                              : _startSpeaking,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _speech.isListening
                                  ? semantic.coral
                                  : semantic.darkChocolate,
                            ),
                            child: Icon(
                              _speech.isListening
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _speech.isListening
                            ? 'Listening... tap again to stop'
                            : 'Tap microphone to start speaking',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: _speech.isListening
                              ? semantic.coral
                              : semantic.textMuted,
                        ),
                      ),
                      if (_speech.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: semantic.coralContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _speech.errorMessage!,
                            style: TextStyle(
                              color: semantic.coral,
                              fontSize: 12.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (_speech.recognizedText.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'RECOGNIZED TEXT',
                          style: theme.textTheme.labelSmall,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: semantic.subtleSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: semantic.cardBorder),
                          ),
                          child: Text(
                            _speech.recognizedText,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (_matchResult != null) ...[
                        const SizedBox(height: 16),
                        _MatchFeedbackCard(result: _matchResult!),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('speaking_retry_button'),
                              onPressed: _retry,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Retry'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              key: const ValueKey('speaking_mark_button'),
                              onPressed: () async {
                                await widget.repository
                                    .markPhrasePracticed(_target.id);
                                if (mounted) {
                                  ScaffoldMessenger.maybeOf(this.context)
                                    ?..clearSnackBars()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Speaking practice recorded!',
                                        ),
                                      ),
                                    );
                                }
                              },
                              icon: const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                              ),
                              label: Text(
                                isPracticed ? 'Practiced' : 'Mark Done',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Note: On-device speech recognition compares recognized words with the target phrase; it does not measure subtle phonetic accent or intonation.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11.4,
                    color: semantic.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _currentIndex > 0
                            ? () => _goTo(_currentIndex - 1)
                            : null,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _currentIndex + 1 < widget.targets.length
                            ? () => _goTo(_currentIndex + 1)
                            : null,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Next Phrase'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MatchFeedbackCard extends StatelessWidget {
  const _MatchFeedbackCard({required this.result});

  final PhraseMatchResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final accent = semantic.accentForScore(result.matchPercent / 100);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: result.isStrongMatch
            ? semantic.successContainer
            : semantic.warningContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedProgressRing(
                value: result.matchPercent / 100,
                size: 46,
                strokeWidth: 4.5,
                activeColor: accent,
                trackColor: semantic.cardBorder,
                center: Text(
                  '${result.matchPercent}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.feedbackTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Word-match feedback',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < result.targetTokens.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: result.matchedIndices.contains(i)
                        ? semantic.teal.withValues(alpha: 0.16)
                        : semantic.coral.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    result.targetTokens[i],
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: result.matchedIndices.contains(i)
                          ? semantic.teal
                          : semantic.coral,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.feedbackDetail,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}
