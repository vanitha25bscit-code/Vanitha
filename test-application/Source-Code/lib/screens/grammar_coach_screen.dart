import 'package:material_ui/material_ui.dart';

import '../services/grammar_checker_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import 'grammar_lessons_screen.dart';

/// Clean AI Grammar Correction screen with simple English explanations,
/// corrected sentences, mic input, and audio playback.
class GrammarCoachScreen extends StatefulWidget {
  const GrammarCoachScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<GrammarCoachScreen> createState() => _GrammarCoachScreenState();
}

class _GrammarCoachScreenState extends State<GrammarCoachScreen> {
  final TextEditingController _controller = TextEditingController();
  final SpeechController _speech = SpeechController();
  GrammarCheckResult? _result;

  static const _samples = [
    "he don't have a apple",
    "i didn't went to college yesterday",
    "we will discuss about this more better plan",
  ];

  @override
  void initState() {
    super.initState();
    _speech.addListener(_onSpeechChanged);
  }

  void _onSpeechChanged() {
    if (!mounted) return;
    if (_speech.recognizedText.isNotEmpty) {
      _controller.text = _speech.recognizedText;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _speech.removeListener(_onSpeechChanged);
    _speech.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _checkGrammar() {
    FocusScope.of(context).unfocus();
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _result = GrammarCheckerService.check(text);
    });
  }

  void _useSample(String sample) {
    _controller.text = sample;
    setState(() {
      _result = GrammarCheckerService.check(sample);
    });
  }

  Future<void> _toggleMic() async {
    if (_speech.isListening) {
      await _speech.stopListening();
      return;
    }
    await widget.ttsController.stop();
    await _speech.startListening(
      onFinalResult: (text) {
        if (!mounted || text.trim().isEmpty) return;
        _controller.text = text.trim();
        setState(() {
          _result = GrammarCheckerService.check(text.trim());
        });
      },
    );
  }

  void _speakCorrected() {
    final corrected = _result?.correctedText ?? '';
    if (corrected.isEmpty) return;
    widget.ttsController.speak(
      corrected,
      id: 'grammar_corrected',
      rate: widget.repository.state.speechRate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI Grammar Coach'),
        actions: [
          TextButton.icon(
            key: const ValueKey('grammar_open_lessons_button'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GrammarLessonsScreen(
                    repository: widget.repository,
                    ttsController: widget.ttsController,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: const Text('Lessons'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text(
            'Type or speak an English sentence to get a corrected version with simple explanations.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: semantic.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          // Input Card
          PremiumSurfaceCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('grammar_input_field'),
                  controller: _controller,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'e.g., he don\'t have a apple',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('grammar_check_button'),
                        onPressed: _checkGrammar,
                        child: const Text('Check Grammar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      key: const ValueKey('grammar_mic_button'),
                      onPressed: _toggleMic,
                      icon: Icon(
                        _speech.isListening
                            ? Icons.stop_rounded
                            : Icons.mic_rounded,
                        size: 19,
                        color: _speech.isListening
                            ? semantic.coral
                            : colorScheme.primary,
                      ),
                      label: Text(_speech.isListening ? 'Stop' : 'Speak'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final sample in _samples)
                      ActionChip(
                        label: Text(
                          sample,
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () => _useSample(sample),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_result != null) ...[
            // Corrected Sentence Card
            PremiumSurfaceCard(
              padding: const EdgeInsets.all(18),
              accentColor: semantic.teal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _result!.hasIssues
                        ? 'CORRECTED SENTENCE'
                        : 'LOOKS GOOD!',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.teal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result!.correctedText,
                    key: const ValueKey('grammar_corrected_text'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const ValueKey('grammar_listen_button'),
                    onPressed: _speakCorrected,
                    icon: const Icon(Icons.volume_up_rounded, size: 19),
                    label: const Text('Listen to Corrected Sentence'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Explanations Card
            PremiumSurfaceCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _result!.hasIssues
                        ? 'Simple Explanations (${_result!.issues.length})'
                        : 'No Common Errors Found',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (!_result!.hasIssues)
                    Text(
                      'Nice work! Your sentence looks clear and grammatically correct.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: semantic.textMuted,
                      ),
                    )
                  else
                    for (var i = 0; i < _result!.issues.length; i++) ...[
                      _IssueRow(issue: _result!.issues[i]),
                      if (i != _result!.issues.length - 1)
                        const Divider(height: 18),
                    ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({required this.issue});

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
          ),
        ),
      ],
    );
  }
}
