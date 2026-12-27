import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

@immutable
class ListeningExercise {
  const ListeningExercise({
    required this.id,
    required this.title,
    required this.level,
    required this.audioScript,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String title;
  final String level;
  final String audioScript;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Clean English Listening Practice screen with adjustable natural TTS speed,
/// optional transcript reveal, and interactive comprehension exercises.
class ListeningPracticeScreen extends StatefulWidget {
  const ListeningPracticeScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<ListeningPracticeScreen> createState() =>
      _ListeningPracticeScreenState();
}

class _ListeningPracticeScreenState extends State<ListeningPracticeScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  bool _showTranscript = false;
  bool _slowSpeed = false;
  int _correctCount = 0;
  final Set<int> _answeredIndices = <int>{};

  static const _exercises = <ListeningExercise>[
    ListeningExercise(
      id: 'lis_cafe',
      title: 'Ordering at a Cafe',
      level: 'Beginner',
      audioScript:
          'Good morning! Could I please get one hot coffee with less sugar and a vegetable sandwich to go?',
      question: 'What did the customer ask to change in the coffee?',
      options: [
        'Extra milk',
        'Less sugar',
        'Iced instead of hot',
        'A larger cup',
      ],
      correctIndex: 1,
      explanation: 'The customer specifically asked for "hot coffee with less sugar".',
    ),
    ListeningExercise(
      id: 'lis_appointment',
      title: 'Appointment Reschedule',
      level: 'Beginner',
      audioScript:
          'Hello, this is City Care Clinic calling to confirm your checkup on Friday at ten thirty in the morning. Please arrive ten minutes early.',
      question: 'What time should the patient arrive?',
      options: [
        '10:00 AM',
        '10:20 AM',
        '10:30 AM',
        '10:40 AM',
      ],
      correctIndex: 1,
      explanation: 'Ten minutes before 10:30 AM is 10:20 AM.',
    ),
    ListeningExercise(
      id: 'lis_standup',
      title: 'Team Morning Update',
      level: 'Intermediate',
      audioScript:
          'Yesterday I completed the login page design. Today I will test it on mobile devices, and I am waiting on feedback from Priya before starting the settings screen.',
      question: 'What is the speaker waiting on?',
      options: [
        'A new laptop',
        'Feedback from Priya',
        'Approval from a client',
        'The final report',
      ],
      correctIndex: 1,
      explanation: 'The speaker said "waiting on feedback from Priya".',
    ),
    ListeningExercise(
      id: 'lis_directions',
      title: 'Directions to the Station',
      level: 'Beginner',
      audioScript:
          'Go straight down this street past the pharmacy, then turn right at the traffic light. The train station is right opposite the public park.',
      question: 'Where should you turn right?',
      options: [
        'Before the pharmacy',
        'At the traffic light',
        'Inside the park',
        'At the bus stop',
      ],
      correctIndex: 1,
      explanation: 'The speaker instructed to "turn right at the traffic light".',
    ),
    ListeningExercise(
      id: 'lis_interview',
      title: 'Interview Follow-Up',
      level: 'Intermediate',
      audioScript:
          'Thank you for speaking with us today. We will review all candidate notes this week and send you an email update by next Tuesday afternoon.',
      question: 'When will the candidate receive an update?',
      options: [
        'Tomorrow morning',
        'This Friday evening',
        'Next Tuesday afternoon',
        'Next month',
      ],
      correctIndex: 2,
      explanation: 'The interviewer promised an email update "by next Tuesday afternoon".',
    ),
    ListeningExercise(
      id: 'lis_delivery',
      title: 'Package Delivery Call',
      level: 'Beginner',
      audioScript:
          'Hi, I am calling from Express Delivery. I am outside your blue apartment gate with your parcel. Could you please share the four-digit code?',
      question: 'What does the delivery driver need from you?',
      options: [
        'Your email address',
        'A four-digit code',
        'Directions to the park',
        'A signature on paper',
      ],
      correctIndex: 1,
      explanation: 'The driver asked for "the four-digit code" to complete delivery.',
    ),
  ];

  ListeningExercise get _current => _exercises[_currentIndex];

  void _playAudio() {
    final rate = _slowSpeed ? 0.34 : 0.48;
    widget.ttsController.speak(
      _current.audioScript,
      id: 'lis_${_current.id}',
      rate: rate,
    );
  }

  void _stopAudio() {
    widget.ttsController.stop();
  }

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = index;
      if (!_answeredIndices.contains(_currentIndex)) {
        _answeredIndices.add(_currentIndex);
        if (index == _current.correctIndex) {
          _correctCount++;
        }
      }
    });
  }

  void _goTo(int index) {
    _stopAudio();
    setState(() {
      _currentIndex = index;
      _selectedOption = null;
      _showTranscript = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final progress = (_currentIndex + 1) / _exercises.length;
    final isCorrect =
        _selectedOption != null && _selectedOption == _current.correctIndex;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Listening Practice'),
      ),
      body: ListenableBuilder(
        listenable: widget.ttsController,
        builder: (context, _) {
          final isSpeaking = widget.ttsController.isSpeaking;

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Clip ${_currentIndex + 1} of ${_exercises.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: semantic.textMuted,
                    ),
                  ),
                  MetaPill(
                    label: 'Score: $_correctCount/${_exercises.length}',
                    backgroundColor: semantic.successContainer,
                    foregroundColor: semantic.teal,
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

              // Audio Player Card
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _current.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        MetaPill(
                          label: _current.level,
                          backgroundColor: semantic.infoContainer,
                          foregroundColor: colorScheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('listening_play_button'),
                            onPressed: isSpeaking ? _stopAudio : _playAudio,
                            icon: Icon(
                              isSpeaking
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                              size: 22,
                            ),
                            label: Text(
                              isSpeaking ? 'Stop Audio' : 'Play Audio',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          key: const ValueKey('listening_slow_chip'),
                          selected: _slowSpeed,
                          label: const Text('Slow'),
                          onSelected: (selected) {
                            setState(() => _slowSpeed = selected);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const ValueKey('listening_transcript_toggle'),
                        onPressed: () {
                          setState(() => _showTranscript = !_showTranscript);
                        },
                        icon: Icon(
                          _showTranscript
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 17,
                        ),
                        label: Text(
                          _showTranscript
                              ? 'Hide Transcript'
                              : 'Show Transcript',
                        ),
                      ),
                    ),
                    if (_showTranscript) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: semantic.subtleSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: semantic.cardBorder),
                        ),
                        child: Text(
                          _current.audioScript,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Question & Options Card
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'COMPREHENSION CHECK',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _current.question,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < _current.options.length; i++) ...[
                      _OptionTile(
                        text: _current.options[i],
                        state: _optionStateFor(i),
                        onTap: () => _selectOption(i),
                      ),
                      if (i != _current.options.length - 1)
                        const SizedBox(height: 8),
                    ],
                    if (_selectedOption != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? semantic.successContainer
                              : semantic.coralContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${isCorrect ? 'Correct! ' : 'Not quite. '}${_current.explanation}',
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
              const SizedBox(height: 20),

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
                      key: const ValueKey('listening_next_button'),
                      onPressed: _currentIndex < _exercises.length - 1
                          ? () => _goTo(_currentIndex + 1)
                          : () => Navigator.of(context).pop(),
                      child: Text(
                        _currentIndex < _exercises.length - 1
                            ? 'Next Clip'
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

  _OptionState _optionStateFor(int index) {
    if (_selectedOption == null) return _OptionState.idle;
    if (index == _current.correctIndex) return _OptionState.correct;
    if (index == _selectedOption) return _OptionState.wrong;
    return _OptionState.idle;
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    final bg = switch (state) {
      _OptionState.correct => semantic.successContainer,
      _OptionState.wrong => semantic.coralContainer,
      _OptionState.idle => semantic.subtleSurface,
    };
    final border = switch (state) {
      _OptionState.correct => semantic.teal,
      _OptionState.wrong => semantic.coral,
      _OptionState.idle => semantic.cardBorder,
    };
    final icon = switch (state) {
      _OptionState.correct => Icons.check_circle_rounded,
      _OptionState.wrong => Icons.cancel_rounded,
      _OptionState.idle => Icons.radio_button_unchecked_rounded,
    };
    final iconColor = switch (state) {
      _OptionState.correct => semantic.teal,
      _OptionState.wrong => semantic.coral,
      _OptionState.idle => semantic.textMuted,
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
