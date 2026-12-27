import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calloralang/data/curriculum_data.dart';
import 'package:calloralang/data/flashcard_data.dart';
import 'package:calloralang/data/learning_data.dart';
import 'package:calloralang/data/writing_data.dart';
import 'package:calloralang/models/progress_models.dart';
import 'package:calloralang/screens/flashcard_screen.dart';
import 'package:calloralang/screens/practice_screen.dart';
import 'package:calloralang/screens/streak_screen.dart';
import 'package:calloralang/screens/writing_practice_screen.dart';
import 'package:calloralang/services/progress_repository.dart';
import 'package:calloralang/services/voice_service.dart';
import 'package:calloralang/services/writing_coach_service.dart';

void main() {
  group('study streak progress', () {
    test('calculates current and longest streaks from study dates', () {
      final progress = UserProgress(
        studyDates: const {
          '2026-12-24',
          '2026-12-25',
          '2026-12-26',
        },
      );

      expect(
        progress.currentStreak(today: DateTime.utc(2026, 12, 26)),
        3,
      );
      expect(
        progress.currentStreak(today: DateTime.utc(2026, 12, 27)),
        3,
      );
      expect(
        progress.currentStreak(today: DateTime.utc(2026, 12, 28)),
        0,
      );
      expect(progress.longestStreak, 3);
      expect(progress.studiedOn(DateTime.utc(2026, 12, 25)), isTrue);
      expect(progress.studiedOn(DateTime.utc(2026, 12, 23)), isFalse);
    });

    test('study dates and writing scores persist through JSON', () {
      final progress = UserProgress(
        studyDates: const {'2026-12-24', '2026-12-25'},
        writingScores: const {'writing_voicemail': 82},
        themeModeName: 'dark',
      );

      final restored = UserProgress.fromJson(progress.toJson());
      expect(restored, progress);
      expect(restored.studyDates, {'2026-12-24', '2026-12-25'});
      expect(restored.writingScoreFor('writing_voicemail'), 82);
    });

    test('writing scores keep the best score and reset with learner data', () {
      final progress = UserProgress.empty()
          .markStudyDay(DateTime.utc(2026, 12, 27))
          .saveWritingScore('writing_voicemail', 78)
          .saveWritingScore('writing_voicemail', 65)
          .saveWritingScore('writing_reschedule', 120);

      expect(progress.currentStreak(today: DateTime.utc(2026, 12, 27)), 1);
      expect(progress.writingScoreFor('writing_voicemail'), 78);
      expect(progress.writingScoreFor('writing_reschedule'), 100);
      expect(progress.completedWritingCount, 2);

      final cleared = progress.clearLearnerData();
      expect(cleared.writingScores, isEmpty);
      expect(cleared.studyDates, isEmpty);
    });

    test('repository saves writing scores and marks a study day', () async {
      final store = InMemoryProgressStore();
      final repository = ProgressRepository(store: store);
      await repository.load();

      await repository.saveWritingScore('writing_voicemail', 86);
      await repository.saveWritingScore('writing_voicemail', 70);

      final saved = await store.load();
      expect(saved.writingScoreFor('writing_voicemail'), 86);
      expect(saved.studiedOn(DateTime.now()), isTrue);
      expect(saved.currentStreak(), 1);
    });
  });

  group('flashcard deck data', () {
    test('builds vocabulary and phrase decks from app content', () {
      expect(vocabularyFlashcards.length, dailyVocabularyWords.length);
      expect(phraseFlashcards.length, allCurriculumPhrases.length);
      expect(vocabularyFlashcards.first.kind, FlashcardKind.vocabulary);
      expect(phraseFlashcards.first.kind, FlashcardKind.phrase);
      expect(vocabularyFlashcards.first.front, isNotEmpty);
      expect(vocabularyFlashcards.first.back, isNotEmpty);
    });

    test('saved deck returns only bookmarked vocabulary and phrases', () {
      final wordId = vocabularyFlashcards[1].sourceId;
      final phraseId = phraseFlashcards[1].sourceId;
      final saved = savedFlashcards(
        wordIds: {wordId, 'missing_word'},
        phraseIds: {phraseId, 'missing_phrase'},
      );

      expect(saved.length, 2);
      expect(
        saved.any((card) =>
            card.kind == FlashcardKind.vocabulary &&
            card.sourceId == wordId),
        isTrue,
      );
      expect(
        saved.any((card) =>
            card.kind == FlashcardKind.phrase && card.sourceId == phraseId),
        isTrue,
      );
    });
  });

  group('writing practice', () {
    test('all model answers score strongly and cover key details', () {
      expect(writingExercises.length, 6);
      for (final exercise in writingExercises) {
        final feedback = WritingCoachService.evaluate(
          exercise: exercise,
          text: exercise.sampleAnswer,
        );
        expect(
          feedback.scorePercent,
          greaterThanOrEqualTo(90),
          reason: exercise.id,
        );
        expect(feedback.missingKeyPhrases, isEmpty, reason: exercise.id);
        expect(feedback.hasGrammarIssues, isFalse, reason: exercise.id);
        expect(feedback.isStrong, isTrue, reason: exercise.id);
      }
    });

    test('short answers get missing-detail and length suggestions', () {
      final feedback = WritingCoachService.evaluate(
        exercise: writingExercises.first,
        text: 'Hello',
      );

      expect(feedback.scorePercent, lessThan(70));
      expect(feedback.isStrong, isFalse);
      expect(feedback.missingKeyPhrases, isNotEmpty);
      expect(
        feedback.suggestions.any((tip) => tip.contains('more word')),
        isTrue,
      );
    });

    test('empty answers are not marked strong', () {
      final feedback = WritingCoachService.evaluate(
        exercise: writingExercises.first,
        text: '   ',
      );

      expect(feedback.scorePercent, 0);
      expect(feedback.wordCount, 0);
      expect(feedback.suggestions, isNotEmpty);
    });
  });

  group('feature screens', () {
    testWidgets('StreakScreen shows the current study streak',
        (WidgetTester tester) async {
      final today = DateTime.utc(2026, 12, 27);
      final repo = ProgressRepository(
        store: InMemoryProgressStore(
          UserProgress(
            studyDates: {
              UserProgress.dateKey(today.subtract(const Duration(days: 1))),
              UserProgress.dateKey(today),
            },
          ),
        ),
      );
      await repo.load();

      await tester.pumpWidget(
        MaterialApp(
          home: StreakScreen(repository: repo, now: today),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Study Streak'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('streak_current_count')),
        findsOneWidget,
      );
      expect(find.text('2 days in a row'), findsOneWidget);
      expect(find.text('Last 7 Days'), findsOneWidget);
    });

    testWidgets('Practice hub opens flashcards and writing practice',
        (WidgetTester tester) async {
      final repo = ProgressRepository(store: InMemoryProgressStore());
      await repo.load();
      final tts = TtsController();
      addTearDown(tts.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PracticeScreen(
              repository: repo,
              ttsController: tts,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listScrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      final writingCard = find.byKey(const ValueKey('practice_writing_card'));
      await tester.scrollUntilVisible(
        writingCard,
        300,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(writingCard);
      await tester.pumpAndSettle();
      expect(find.text('Writing Practice'), findsOneWidget);

      Navigator.of(tester.element(find.text('Writing Practice'))).pop();
      await tester.pumpAndSettle();

      final flashcardsCard =
          find.byKey(const ValueKey('practice_flashcards_card'));
      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        flashcardsCard,
        300,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(flashcardsCard);
      await tester.pumpAndSettle();
      expect(find.text('Flashcards'), findsOneWidget);
    });

    testWidgets('FlashcardScreen reveals answers and saves review cards',
        (WidgetTester tester) async {
      final repo = ProgressRepository(store: InMemoryProgressStore());
      await repo.load();
      final tts = TtsController();
      addTearDown(tts.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: FlashcardScreen(
            repository: repo,
            ttsController: tts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('flashcard_front_text')),
        findsOneWidget,
      );
      final showButton = find.byKey(const ValueKey('flashcard_show_button'));
      await tester.ensureVisible(showButton);
      await tester.pumpAndSettle();
      await tester.tap(showButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('flashcard_back_text')), findsOneWidget);

      final reviewButton =
          find.byKey(const ValueKey('flashcard_review_button'));
      await tester.ensureVisible(reviewButton);
      await tester.pumpAndSettle();
      await tester.tap(reviewButton);
      await tester.pumpAndSettle();

      expect(repo.state.bookmarkedWordIds, isNotEmpty);
      expect(repo.state.studiedOn(DateTime.now()), isTrue);

      final savedChip = find.byKey(const ValueKey('flashcard_deck_saved'));
      await tester.ensureVisible(savedChip);
      await tester.pumpAndSettle();
      await tester.tap(savedChip);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('flashcards_empty_state')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('flashcard_front_text')),
        findsOneWidget,
      );
    });

    testWidgets('WritingPracticeScreen scores and saves a model answer',
        (WidgetTester tester) async {
      final repo = ProgressRepository(store: InMemoryProgressStore());
      await repo.load();
      final tts = TtsController();
      addTearDown(tts.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: WritingPracticeScreen(
            repository: repo,
            ttsController: tts,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final exercise = writingExercises.first;
      final listScrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      final input = find.byKey(const ValueKey('writing_input_field'));
      await tester.scrollUntilVisible(input, 250, scrollable: listScrollable);
      await tester.pumpAndSettle();
      await tester.enterText(input, exercise.sampleAnswer);
      await tester.pumpAndSettle();

      final checkButton = find.byKey(const ValueKey('writing_check_button'));
      await tester.ensureVisible(checkButton);
      await tester.pumpAndSettle();
      await tester.tap(checkButton);
      await tester.pumpAndSettle();

      expect(
        repo.state.writingScoreFor(exercise.id),
        greaterThanOrEqualTo(90),
      );
      expect(repo.state.studiedOn(DateTime.now()), isTrue);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('writing_feedback_card')),
        250,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('writing_feedback_card')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('writing_score_text')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('writing_sample_answer_text')),
        300,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('writing_sample_answer_text')),
        findsOneWidget,
      );
      expect(find.text(exercise.sampleAnswer), findsOneWidget);
    });
  });
}
