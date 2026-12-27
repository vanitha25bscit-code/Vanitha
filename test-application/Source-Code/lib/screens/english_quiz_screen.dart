import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Clean English Quizzes screen with questions, instant feedback, live score,
/// and a simple results summary.
class EnglishQuizScreen extends StatefulWidget {
  const EnglishQuizScreen({super.key, this.repository});

  final ProgressRepository? repository;

  @override
  State<EnglishQuizScreen> createState() => _EnglishQuizScreenState();
}

class _EnglishQuizScreenState extends State<EnglishQuizScreen> {
  static const _allQuestions = <QuizQuestion>[
    QuizQuestion(
      id: 'q1',
      category: 'Grammar',
      question: 'Choose the correct sentence:',
      options: [
        "She don't like tea.",
        "She doesn't like tea.",
        "She doesn't likes tea.",
        'She not like tea.',
      ],
      correctIndex: 1,
      explanation: 'Use "doesn\'t" with he/she/it and keep the verb in its base form.',
    ),
    QuizQuestion(
      id: 'q2',
      category: 'Grammar',
      question: 'Fill in the blank: I ate ___ apple this morning.',
      options: ['a', 'an', 'the', 'no article'],
      correctIndex: 1,
      explanation: 'Use "an" before words that start with a vowel sound like "apple".',
    ),
    QuizQuestion(
      id: 'q3',
      category: 'Grammar',
      question: 'Which sentence is correct for the past tense?',
      options: [
        "I didn't went to office.",
        "I didn't go to office.",
        "I didn't going to office.",
        'I not went to office.',
      ],
      correctIndex: 1,
      explanation: 'After "didn\'t", always use the base verb ("go").',
    ),
    QuizQuestion(
      id: 'q4',
      category: 'Grammar',
      question: 'My interview is ___ Monday ___ 10:00 AM.',
      options: ['in / on', 'on / at', 'at / in', 'on / in'],
      correctIndex: 1,
      explanation: 'Use "on" for days and "at" for exact clock times.',
    ),
    QuizQuestion(
      id: 'q5',
      category: 'Vocabulary',
      question: 'What does "punctual" mean?',
      options: [
        'Arriving on time',
        'Speaking very fast',
        'Feeling nervous',
        'Working late at night',
      ],
      correctIndex: 0,
      explanation: '"Punctual" means arriving or finishing at the exact agreed time.',
    ),
    QuizQuestion(
      id: 'q6',
      category: 'Vocabulary',
      question: 'Choose the best synonym for "concise":',
      options: ['Long and detailed', 'Short and clear', 'Confusing', 'Loud'],
      correctIndex: 1,
      explanation: '"Concise" means giving information clearly in just a few words.',
    ),
    QuizQuestion(
      id: 'q7',
      category: 'Vocabulary',
      question: 'If you want to change a meeting to a new date, you ___ it.',
      options: ['exchange', 'reschedule', 'whisper', 'complain'],
      correctIndex: 1,
      explanation: '"Reschedule" means moving a planned meeting or appointment to another time.',
    ),
    QuizQuestion(
      id: 'q8',
      category: 'Speaking',
      question: 'Which phrase is the most polite way to ask someone to repeat?',
      options: [
        'What did you say?',
        'Repeat again!',
        'Could you please repeat that?',
        'Say louder.',
      ],
      correctIndex: 2,
      explanation: '"Could you please repeat that?" is polite and natural in any setting.',
    ),
    QuizQuestion(
      id: 'q9',
      category: 'Speaking',
      question: 'How do you politely ask to put a caller on hold?',
      options: [
        'Wait here.',
        'Stop talking.',
        'May I put you on hold for just a moment?',
        'Hold phone now.',
      ],
      correctIndex: 2,
      explanation: 'Always ask permission politely before placing a caller on hold.',
    ),
    QuizQuestion(
      id: 'q10',
      category: 'Speaking',
      question: 'Choose the most natural sentence:',
      options: [
        'Let us discuss about the project.',
        'This plan is more better.',
        'She is good at English.',
        'I am agree with you.',
      ],
      correctIndex: 2,
      explanation: 'Say "good at", "discuss the project", "better", and "I agree".',
    ),
  ];

  String _selectedCategory = 'All';
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _finished = false;

  List<QuizQuestion> get _questions {
    if (_selectedCategory == 'All') return _allQuestions;
    return _allQuestions
        .where((q) => q.category == _selectedCategory)
        .toList();
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  void _pickOption(int index) {
    if (_selectedOption != null) return;
    final current = _questions[_currentIndex];
    setState(() {
      _selectedOption = index;
      if (index == current.correctIndex) {
        _score++;
      }
    });
  }

  void _next() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
    } else {
      widget.repository?.recordStudyActivity();
      setState(() => _finished = true);
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final questions = _questions;
    const categories = ['All', 'Grammar', 'Vocabulary', 'Speaking'];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('English Quizzes'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in categories) ...[
                  ChoiceChip(
                    selected: _selectedCategory == cat,
                    label: Text(cat),
                    onSelected: (_) => _selectCategory(cat),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_finished)
            _buildSummary(context, questions.length)
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${_currentIndex + 1} of ${questions.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: semantic.textMuted,
                  ),
                ),
                MetaPill(
                  label: 'Score: $_score',
                  backgroundColor: semantic.successContainer,
                  foregroundColor: semantic.teal,
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedGradientBar(
              value: (_currentIndex + 1) / questions.length,
              height: 6,
              colors: [colorScheme.primary],
            ),
            const SizedBox(height: 16),
            _buildQuestionCard(context, questions[_currentIndex]),
            const SizedBox(height: 18),
            FilledButton(
              key: const ValueKey('quiz_next_button'),
              onPressed: _selectedOption == null ? null : _next,
              child: Text(
                _currentIndex < questions.length - 1
                    ? 'Next Question'
                    : 'See Results',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionCard(BuildContext context, QuizQuestion q) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final isCorrect =
        _selectedOption != null && _selectedOption == q.correctIndex;

    return PremiumSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: MetaPill(
              label: q.category,
              backgroundColor: semantic.infoContainer,
              foregroundColor: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            q.question,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < q.options.length; i++) ...[
            _QuizOptionTile(
              text: q.options[i],
              isCorrect: _selectedOption != null && i == q.correctIndex,
              isWrong: _selectedOption == i && i != q.correctIndex,
              onTap: () => _pickOption(i),
            ),
            if (i != q.options.length - 1) const SizedBox(height: 8),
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
                '${isCorrect ? 'Correct! ' : 'Not quite. '}${q.explanation}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context, int total) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final percent = total == 0 ? 0 : ((_score / total) * 100).round();

    return PremiumSurfaceCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        children: [
          AnimatedProgressRing(
            value: total == 0 ? 0 : _score / total,
            size: 100,
            strokeWidth: 8,
            activeColor: semantic.teal,
            trackColor: semantic.cardBorder,
            center: Text(
              '$percent%',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'You scored $_score out of $total',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            percent >= 80
                ? 'Great job! Your English basics are strong.'
                : percent >= 50
                    ? 'Good effort! Review the explanations and try again.'
                    : 'Keep practicing! Every quiz helps you improve.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: semantic.textMuted,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey('quiz_retake_button'),
              onPressed: _restart,
              child: const Text('Retake Quiz'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  const _QuizOptionTile({
    required this.text,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final String text;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    final bg = isCorrect
        ? semantic.successContainer
        : isWrong
            ? semantic.coralContainer
            : semantic.subtleSurface;
    final border = isCorrect
        ? semantic.teal
        : isWrong
            ? semantic.coral
            : semantic.cardBorder;
    final icon = isCorrect
        ? Icons.check_circle_rounded
        : isWrong
            ? Icons.cancel_rounded
            : Icons.radio_button_unchecked_rounded;
    final iconColor = isCorrect
        ? semantic.teal
        : isWrong
            ? semantic.coral
            : semantic.textMuted;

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
