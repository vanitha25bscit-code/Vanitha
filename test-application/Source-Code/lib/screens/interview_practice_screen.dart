import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

@immutable
class InterviewQuestion {
  const InterviewQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.sampleAnswer,
    required this.tip,
  });

  final String id;
  final String category;
  final String question;
  final String sampleAnswer;
  final String tip;
}

/// Real-life AI Interview Practice screen with spoken questions (TTS),
/// live microphone answers (STT), coaching tips, and model spoken answers.
class InterviewPracticeScreen extends StatefulWidget {
  const InterviewPracticeScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<InterviewPracticeScreen> createState() =>
      _InterviewPracticeScreenState();
}

class _InterviewPracticeScreenState extends State<InterviewPracticeScreen> {
  final SpeechController _speech = SpeechController();
  final TextEditingController _answerController = TextEditingController();

  int _currentIndex = 0;
  bool _showSampleAnswer = false;
  String? _submittedAnswer;

  static const _questions = <InterviewQuestion>[
    InterviewQuestion(
      id: 'int_intro',
      category: 'Introduction',
      question: 'Tell me a little about yourself.',
      sampleAnswer:
          'I am a recent computer science graduate who enjoys building clean mobile applications. During college, I led a team project to create an English learning app. I am excited to bring my problem-solving skills and curiosity to your team.',
      tip: 'Keep it under 60 seconds: present role, one highlight, and why you are here.',
    ),
    InterviewQuestion(
      id: 'int_why_role',
      category: 'Motivation',
      question: 'Why are you interested in this role?',
      sampleAnswer:
          'I admire how your team focuses on practical products that help everyday users. This role matches my strengths in communication and software development, and it gives me a clear chance to learn and contribute right away.',
      tip: 'Connect one thing you like about the company to one strength you offer.',
    ),
    InterviewQuestion(
      id: 'int_strengths',
      category: 'Strengths',
      question: 'What would you say is your biggest strength?',
      sampleAnswer:
          'My biggest strength is staying calm and organized under deadlines. For example, during our final semester submission, I broke the work into daily milestones so our group finished two days early with strong quality.',
      tip: 'Back up your strength with one short real-life example.',
    ),
    InterviewQuestion(
      id: 'int_weakness',
      category: 'Growth',
      question: 'What is one area you are currently working to improve?',
      sampleAnswer:
          'I used to hesitate when speaking in large meetings. To improve, I started preparing three short talking points beforehand and practicing aloud for five minutes each morning. I feel much more confident now.',
      tip: 'Share a real skill you are actively improving—not a fake weakness.',
    ),
    InterviewQuestion(
      id: 'int_challenge',
      category: 'Problem Solving',
      question: 'Tell me about a challenge you faced and how you solved it.',
      sampleAnswer:
          'In a group project, our team missed a feature deadline because requirements were unclear. I suggested a quick fifteen-minute call, wrote down clear tasks for each member, and tracked daily progress. We delivered the demo smoothly.',
      tip: 'Use the simple Problem → Action → Result flow.',
    ),
    InterviewQuestion(
      id: 'int_teamwork',
      category: 'Teamwork',
      question: 'How do you handle working with teammates who have different ideas?',
      sampleAnswer:
          'I listen carefully to understand their point of view first. Then I compare both options against the project goal so we can pick the most practical solution together and keep the tone respectful.',
      tip: 'Highlight listening, respect, and focusing on the shared goal.',
    ),
    InterviewQuestion(
      id: 'int_future',
      category: 'Goals',
      question: 'Where do you see yourself in the next two to three years?',
      sampleAnswer:
          'In the next two to three years, I want to deepen my technical skills, take ownership of larger features, and help mentor newer teammates while growing alongside the company.',
      tip: 'Focus on learning, reliability, and growing inside the role.',
    ),
    InterviewQuestion(
      id: 'int_questions',
      category: 'Closing',
      question: 'Do you have any questions for me about this role?',
      sampleAnswer:
          'Yes, thank you! What does a successful first ninety days look like for someone joining your team in this position?',
      tip: 'Asking one thoughtful question shows genuine preparation.',
    ),
  ];

  InterviewQuestion get _current => _questions[_currentIndex];

  @override
  void initState() {
    super.initState();
    _speech.addListener(_onSpeechChanged);
  }

  void _onSpeechChanged() {
    if (!mounted) return;
    if (_speech.recognizedText.isNotEmpty) {
      _answerController.text = _speech.recognizedText;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _speech.removeListener(_onSpeechChanged);
    _speech.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _speech.stopListening();
    widget.ttsController.stop();
    setState(() {
      _currentIndex = index;
      _showSampleAnswer = false;
      _submittedAnswer = null;
      _answerController.clear();
      _speech.clearTranscript();
    });
  }

  Future<void> _speakQuestion() async {
    await _speech.stopListening();
    await widget.ttsController.speak(
      _current.question,
      id: 'q_${_current.id}',
      rate: widget.repository.state.speechRate,
    );
  }

  Future<void> _speakSample() async {
    await _speech.stopListening();
    await widget.ttsController.speak(
      _current.sampleAnswer,
      id: 'a_${_current.id}',
      rate: widget.repository.state.speechRate,
    );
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
        setState(() {
          _answerController.text = text.trim();
          _submittedAnswer = text.trim();
        });
      },
    );
  }

  void _reviewAnswer() {
    final text = _answerController.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _submittedAnswer = text);
  }

  String _feedbackFor(String answer) {
    final words =
        answer.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (words < 10) {
      return 'Good start ($words words). Try adding one short example to make your answer stronger.';
    }
    if (words < 28) {
      return 'Clear and concise ($words words)! You can also listen to the model answer below for extra phrasing ideas.';
    }
    return 'Great detail ($words words)! Keep your delivery calm and steady with brief pauses between sentences.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI Interview Practice'),
      ),
      body: ListenableBuilder(
        listenable: widget.ttsController,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: semantic.textMuted,
                    ),
                  ),
                  MetaPill(
                    label: _current.category,
                    backgroundColor: semantic.infoContainer,
                    foregroundColor: colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AnimatedGradientBar(
                value: progress,
                height: 6,
                colors: [colorScheme.primary],
              ),
              const SizedBox(height: 16),

              // Question Card
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INTERVIEWER',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _current.question,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tip: ${_current.tip}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      key: const ValueKey('interview_listen_question_button'),
                      onPressed: _speakQuestion,
                      icon: const Icon(Icons.volume_up_rounded, size: 19),
                      label: const Text('Listen to Question'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Answer Input / Mic Card
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'YOUR SPOKEN ANSWER',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: semantic.teal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const ValueKey('interview_answer_field'),
                      controller: _answerController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            'Tap Speak Answer to use your microphone, or type your answer here...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('interview_mic_button'),
                            onPressed: _toggleMic,
                            style: FilledButton.styleFrom(
                              backgroundColor: _speech.isListening
                                  ? semantic.coral
                                  : colorScheme.primary,
                            ),
                            icon: Icon(
                              _speech.isListening
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              size: 19,
                            ),
                            label: Text(
                              _speech.isListening
                                  ? 'Stop Listening'
                                  : 'Speak Answer',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          key: const ValueKey('interview_check_button'),
                          onPressed: _reviewAnswer,
                          child: const Text('Check'),
                        ),
                      ],
                    ),
                    if (_submittedAnswer != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: semantic.successContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: semantic.teal.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          _feedbackFor(_submittedAnswer!),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Model Spoken Answer
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Model Spoken Answer',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('interview_toggle_sample_button'),
                          onPressed: () {
                            setState(
                              () => _showSampleAnswer = !_showSampleAnswer,
                            );
                          },
                          child: Text(_showSampleAnswer ? 'Hide' : 'Show'),
                        ),
                      ],
                    ),
                    if (_showSampleAnswer) ...[
                      const SizedBox(height: 8),
                      Text(
                        _current.sampleAnswer,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          key: const ValueKey('interview_listen_sample_button'),
                          onPressed: _speakSample,
                          icon: const Icon(Icons.volume_up_rounded, size: 19),
                          label: const Text('Listen to Model Answer'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Navigation
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _currentIndex > 0
                          ? () => _goTo(_currentIndex - 1)
                          : null,
                      child: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('interview_next_button'),
                      onPressed: _currentIndex < _questions.length - 1
                          ? () => _goTo(_currentIndex + 1)
                          : () => Navigator.of(context).pop(),
                      child: Text(
                        _currentIndex < _questions.length - 1
                            ? 'Next Question'
                            : 'Finish',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
