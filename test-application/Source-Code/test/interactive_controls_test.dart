import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calloralang/data/curriculum_data.dart';
import 'package:calloralang/main.dart';
import 'package:calloralang/models/progress_models.dart';
import 'package:calloralang/screens/call_simulator_screen.dart';
import 'package:calloralang/screens/practice_screen.dart';
import 'package:calloralang/screens/progress_screen.dart';
import 'package:calloralang/screens/topic_detail_screen.dart';
import 'package:calloralang/screens/topics_screen.dart';
import 'package:calloralang/services/progress_repository.dart';

Finder _mainScrollable() {
  return find.byWidgetPredicate(
    (widget) => widget is Scrollable && widget.restorationId != 'editable',
  );
}

Future<void> _tapVisible(
  WidgetTester tester,
  Finder finder, {
  Finder? scrollable,
}) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: scrollable ?? _mainScrollable(),
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AppShell theme icon button, Home CTAs, and quick cards navigate',
      (WidgetTester tester) async {
    final store = InMemoryProgressStore();
    await tester.pumpWidget(
      CalloraLangApp(store: store, startAsGuest: true),
    );
    await tester.pumpAndSettle();

    // AppBar theme toggle switches theme mode cleanly.
    final appBarToggle = find.byTooltip('Switch to dark theme');
    expect(appBarToggle, findsOneWidget);
    await tester.tap(appBarToggle);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );

    // Home -> Browse Topics button.
    await tester.tap(find.text('Browse Topics'));
    await tester.pumpAndSettle();
    expect(find.text('Telephone Conversation Topics'), findsOneWidget);

    // Back to Home tab -> Voice Conversation hero CTA opens Voice tab.
    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voice Conversation'));
    await tester.pumpAndSettle();
    expect(find.text('Voice Studio'), findsOneWidget);

    // Home -> AI Practice tile opens Practice tab.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('AI Practice'));
    expect(find.text('Interactive Call Simulator'), findsOneWidget);

    // Home -> Course Mastery card opens Progress tab.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Course Mastery'));
    expect(find.text('Offline-First Progress Record'), findsOneWidget);

    // Home -> Daily Telephone Phrase opens its source topic detail.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('View in topic'));
    expect(find.text('Interactive Phrase Bank'), findsOneWidget);

    // Back button returns cleanly to Home (preserving scroll position).
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Daily Telephone Phrase'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('TopicsScreen search clear preserves category; Clear filters resets all',
      (WidgetTester tester) async {
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TopicsScreen(
            repository: repository,
            onOpenTopic: (_) {},
          ),
        ),
      ),
    );

    // Select a category filter chip.
    await tester.tap(find.text('Greetings & Openers'));
    await tester.pumpAndSettle();
    expect(find.text('2 modules'), findsOneWidget);

    // Search for a term with no match.
    await tester.enterText(find.byType(TextField), 'zzznomatch');
    await tester.pumpAndSettle();
    expect(find.text('0 modules'), findsOneWidget);
    expect(find.text('No topics match those filters.'), findsOneWidget);

    // Clear search icon clears text ONLY, keeping category filter (2 modules).
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('2 modules'), findsOneWidget);

    // Clear filters resets both category and search (all 8 modules; header pill + count row).
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('${curriculumTopics.length} modules'), findsNWidgets(2));
  });

  testWidgets('TopicDetailScreen complete toggle, Practice button, and unsaved note dialog',
      (WidgetTester tester) async {
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    final topic = findTopicById('introductions')!;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TopicDetailScreen(
                        repository: repository,
                        topic: topic,
                      ),
                    ),
                  );
                },
                child: const Text('Launch Topic'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Launch Topic'));
    await tester.pumpAndSettle();

    // AppBar complete toggle marks complete and shows feedback.
    await tester.tap(find.byTooltip('Mark topic complete'));
    await tester.pumpAndSettle();
    expect(repository.state.isTopicCompleted(topic.id), isTrue);
    expect(find.text('Topic marked complete'), findsOneWidget);

    // Hero button toggles back to incomplete.
    await tester.tap(find.text('Mark as not completed'));
    await tester.pumpAndSettle();
    expect(repository.state.isTopicCompleted(topic.id), isFalse);

    // Practice This Topic button launches CallSimulatorScreen.
    await tester.tap(find.text('Practice This Topic'));
    await tester.pumpAndSettle();
    expect(find.text('Call Simulator'), findsOneWidget);

    // Return to TopicDetailScreen.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Interactive Phrase Bank'), findsOneWidget);

    // Enter unsaved note text -> Back shows discard dialog.
    final noteField = find.byType(TextField);
    await tester.scrollUntilVisible(
      noteField,
      250,
      scrollable: _mainScrollable(),
    );
    await tester.enterText(noteField, 'Draft unsaved note');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved study note'), findsOneWidget);

    // Keep editing stays on screen.
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Study Notes'), findsOneWidget);

    // Save & leave persists note and pops back.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & leave'));
    await tester.pumpAndSettle();
    expect(find.text('Launch Topic'), findsOneWidget);
    expect(repository.state.noteFor(topic.id), 'Draft unsaved note');
  });

  testWidgets('CallSimulatorScreen prevents double answer, confirms exit, restarts, and exits',
      (WidgetTester tester) async {
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    final topic = findTopicById('introductions')!;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CallSimulatorScreen(
                        repository: repository,
                        topic: topic,
                      ),
                    ),
                  );
                },
                child: const Text('Start Sim'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start Sim'));
    await tester.pumpAndSettle();

    // Answer prompt 1 correctly.
    await _tapVisible(tester, find.text(topic.practicePrompts[0].correctAnswer));
    expect(find.text('Well chosen'), findsOneWidget);

    // Tapping a wrong option afterwards does not change score or feedback.
    final wrongOption = topic.practicePrompts[0].options[1];
    await _tapVisible(tester, find.text(wrongOption));
    expect(find.text('Well chosen'), findsOneWidget);

    // Back button prompts exit confirmation mid-session.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Leave practice call?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Call Simulator'), findsOneWidget);

    // Complete the session.
    await _tapVisible(tester, find.text('Next Prompt'));
    await _tapVisible(tester, find.text(topic.practicePrompts[1].correctAnswer));
    await _tapVisible(tester, find.text('Next Prompt'));
    await _tapVisible(tester, find.text(topic.practicePrompts[2].correctAnswer));
    await _tapVisible(tester, find.text('Finish Call'));
    expect(find.text('Call Complete'), findsOneWidget);
    expect(repository.state.practiceHistory.length, 1);

    // Practice Again resets back to prompt 1.
    await _tapVisible(tester, find.text('Practice Again'));
    expect(find.text('Prompt 1 of 3'), findsOneWidget);

    // Back button exits cleanly when prompt 1 is unanswered.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Start Sim'), findsOneWidget);
  });

  testWidgets('ProgressScreen cards open topic/simulator and phrase remove updates state',
      (WidgetTester tester) async {
    final initial = UserProgress(
      completedTopicIds: {'introductions'},
      learnedPhraseIds: {'p_intro_1'},
      bookmarkedPhraseIds: {'p_intro_2'},
      topicNotes: {'introductions': 'Speak slowly and clearly.'},
      practiceHistory: const [
        PracticeRecord(
          topicId: 'introductions',
          topicTitle: 'Answering & Introducing Yourself',
          correctCount: 3,
          totalCount: 3,
          completedAtIso: '2026-12-20T10:00:00.000Z',
        ),
      ],
    );
    final repository = ProgressRepository(
      store: InMemoryProgressStore(initial),
    );
    await repository.load();

    final openedTopics = <String>[];
    final startedSims = <String>[];
    var exploredTopics = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProgressScreen(
            repository: repository,
            themeMode: ThemeMode.system,
            onThemeModeChanged: (_) {},
            onOpenTopic: (topic) => openedTopics.add(topic.id),
            onStartSimulator: (topic) => startedSims.add(topic.id),
            onExploreTopics: () => exploredTopics = true,
          ),
        ),
      ),
    );

    // Stat card: Topics navigates.
    await _tapVisible(tester, find.text('of ${curriculumTopics.length}'));
    expect(exploredTopics, isTrue);

    // Completed topic card opens topic detail.
    await _tapVisible(tester, find.text('Greetings & Openers'));
    expect(openedTopics, contains('introductions'));

    // Quick-remove learned phrase button updates state.
    await _tapVisible(tester, find.byTooltip('Remove from learned phrases'));
    expect(repository.state.isPhraseLearned('p_intro_1'), isFalse);

    // Saved stat card switches to bookmarked filter.
    await _tapVisible(tester, find.text('bookmarks'));
    expect(find.text('How may I help you today?'), findsOneWidget);

    // Practice history card launches replay simulator.
    await _tapVisible(tester, find.text('100%'));
    expect(startedSims, contains('introductions'));

    // Study note card opens topic detail.
    await _tapVisible(tester, find.text('Speak slowly and clearly.'));
    expect(openedTopics.length, 2);
  });

  testWidgets('PracticeScreen recent practice card replays simulator',
      (WidgetTester tester) async {
    final initial = UserProgress(
      practiceHistory: const [
        PracticeRecord(
          topicId: 'introductions',
          topicTitle: 'Answering & Introducing Yourself',
          correctCount: 2,
          totalCount: 3,
          completedAtIso: '2026-12-20T10:00:00.000Z',
        ),
      ],
    );
    final repository = ProgressRepository(
      store: InMemoryProgressStore(initial),
    );
    await repository.load();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PracticeScreen(repository: repository)),
      ),
    );

    await _tapVisible(
      tester,
      find.text('67%'),
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Call Simulator'), findsOneWidget);
  });
}
