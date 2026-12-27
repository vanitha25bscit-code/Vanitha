import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

@immutable
class GrammarLessonExample {
  const GrammarLessonExample({
    required this.correct,
    this.wrong,
  });

  final String correct;
  final String? wrong;
}

@immutable
class GrammarLesson {
  const GrammarLesson({
    required this.id,
    required this.title,
    required this.level,
    required this.rule,
    required this.tip,
    required this.examples,
  });

  final String id;
  final String title;
  final String level;
  final String rule;
  final String tip;
  final List<GrammarLessonExample> examples;
}

/// Simple, beginner-friendly English grammar lessons with easy explanations,
/// clear examples, and audio playback.
class GrammarLessonsScreen extends StatelessWidget {
  const GrammarLessonsScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  static const _lessons = <GrammarLesson>[
    GrammarLesson(
      id: 'gl_articles',
      title: 'A, An & The',
      level: 'Beginner',
      rule:
          'Use "a" before consonant sounds, "an" before vowel sounds (a, e, i, o, u), and "the" for something specific or already mentioned.',
      tip: 'Listen to the starting sound, not just the first letter (e.g., "a university", "an hour").',
      examples: [
        GrammarLessonExample(
          wrong: 'I ate a apple.',
          correct: 'I ate an apple.',
        ),
        GrammarLessonExample(
          correct: 'She carries a book and an umbrella.',
        ),
        GrammarLessonExample(
          correct: 'Please close the door near you.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'gl_be',
      title: 'Am, Is & Are',
      level: 'Beginner',
      rule:
          'Use "am" with I, "is" with he/she/it or one person, and "are" with you/we/they or more than one person.',
      tip: 'Say the pairs aloud: I am · He is · She is · We are · They are.',
      examples: [
        GrammarLessonExample(
          wrong: 'They is my classmates.',
          correct: 'They are my classmates.',
        ),
        GrammarLessonExample(
          correct: 'I am ready for the interview.',
        ),
        GrammarLessonExample(
          correct: 'He is speaking on the phone.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'gl_do_does',
      title: 'Do & Does (Questions)',
      level: 'Beginner',
      rule:
          'Use "do" with I/you/we/they and "does" with he/she/it. After "does", keep the main verb in its simple base form.',
      tip: 'Never add "-s" to the main verb when "does" or "doesn\'t" is already in the sentence.',
      examples: [
        GrammarLessonExample(
          wrong: "She don't like coffee.",
          correct: "She doesn't like coffee.",
        ),
        GrammarLessonExample(
          correct: 'Do you work on Saturdays?',
        ),
        GrammarLessonExample(
          correct: 'Does he live near the college?',
        ),
      ],
    ),
    GrammarLesson(
      id: 'gl_past',
      title: 'Simple Past with Did',
      level: 'Beginner',
      rule:
          'Use past tense verbs for finished actions (went, ate, saw). After "did" or "didn\'t", always use the base verb (go, eat, see).',
      tip: 'Think: "didn\'t" already shows the past tense, so the second verb stays simple.',
      examples: [
        GrammarLessonExample(
          wrong: "I didn't went yesterday.",
          correct: "I didn't go yesterday.",
        ),
        GrammarLessonExample(
          correct: 'Did you see my message?',
        ),
        GrammarLessonExample(
          correct: 'We finished the project last night.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'gl_prepositions',
      title: 'In, On & At (Time)',
      level: 'Beginner',
      rule:
          'Use "in" for months, years, and parts of the day. Use "on" for days and dates. Use "at" for exact clock times.',
      tip: 'Remember from big to small: IN a month/year → ON a day → AT a time.',
      examples: [
        GrammarLessonExample(
          correct: 'My class starts at 9:00 AM.',
        ),
        GrammarLessonExample(
          correct: 'The interview is on Monday.',
        ),
        GrammarLessonExample(
          correct: 'I started learning English in July.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'gl_polite',
      title: 'Asking Polite Questions',
      level: 'Everyday',
      rule:
          'Swap "Can you" or direct commands with "Could you please" or "Would you mind" to sound warm and professional.',
      tip: 'Polite questions make a great impression on phone calls and at work.',
      examples: [
        GrammarLessonExample(
          wrong: 'Repeat that again.',
          correct: 'Could you please repeat that?',
        ),
        GrammarLessonExample(
          correct: 'May I speak with the manager?',
        ),
        GrammarLessonExample(
          correct: 'Would you mind waiting a moment?',
        ),
      ],
    ),
    GrammarLesson(
      id: 'gl_common',
      title: 'Quick Mistakes to Avoid',
      level: 'Everyday',
      rule:
          'Drop extra repeated words in English phrases like "discuss about", "return back", and "more better".',
      tip: 'Short and clear sentences almost always sound more natural.',
      examples: [
        GrammarLessonExample(
          wrong: 'Let us discuss about the plan.',
          correct: 'Let us discuss the plan.',
        ),
        GrammarLessonExample(
          wrong: 'This version is more better.',
          correct: 'This version is better.',
        ),
        GrammarLessonExample(
          wrong: 'She is good in English.',
          correct: 'She is good at English.',
        ),
      ],
    ),
  ];

  void _speak(String id, String text) {
    ttsController.speak(
      text,
      id: id,
      rate: repository.state.speechRate,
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
        title: const Text('Grammar Lessons'),
      ),
      body: ListenableBuilder(
        listenable: ttsController,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Text(
                'Short, easy-to-follow lessons with clear examples you can listen to aloud.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: semantic.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              for (final lesson in _lessons) ...[
                PremiumSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lesson.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          MetaPill(
                            label: lesson.level,
                            backgroundColor: semantic.infoContainer,
                            foregroundColor: colorScheme.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        lesson.rule,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tip: ${lesson.tip}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.caramel,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < lesson.examples.length; i++) ...[
                        _ExampleTile(
                          id: '${lesson.id}_$i',
                          example: lesson.examples[i],
                          isSpeaking:
                              ttsController.activeId == '${lesson.id}_$i',
                          onSpeak: () => _speak(
                            '${lesson.id}_$i',
                            lesson.examples[i].correct,
                          ),
                        ),
                        if (i != lesson.examples.length - 1)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({
    required this.id,
    required this.example,
    required this.isSpeaking,
    required this.onSpeak,
  });

  final String id;
  final GrammarLessonExample example;
  final bool isSpeaking;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: semantic.subtleSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSpeaking ? semantic.teal : semantic.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (example.wrong != null) ...[
                  Text(
                    example.wrong!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.coral,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  example.correct,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: semantic.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('gl_speak_$id'),
            tooltip: 'Listen to example',
            onPressed: onSpeak,
            icon: Icon(
              isSpeaking ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
              size: 19,
              color: isSpeaking ? semantic.teal : semantic.milkChocolate,
            ),
          ),
        ],
      ),
    );
  }
}
