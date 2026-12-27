import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calloralang/data/curriculum_data.dart';
import 'package:calloralang/main.dart';
import 'package:calloralang/models/progress_models.dart';
import 'package:calloralang/screens/call_simulator_screen.dart';
import 'package:calloralang/screens/topic_detail_screen.dart';
import 'package:calloralang/services/progress_repository.dart';
import 'package:calloralang/theme/app_theme.dart';

const _fontDir = 'C:/src/flutter/bin/cache/artifacts/material_fonts';

Future<ByteData> _fontBytes(String file) async {
  final bytes = File('$_fontDir/$file').readAsBytesSync();
  return ByteData.view(bytes.buffer);
}

Future<void> _loadFonts() async {
  const robotoFiles = [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ];
  for (final family in ['Roboto', 'Ahem']) {
    final roboto = FontLoader(family);
    for (final file in robotoFiles) {
      roboto.addFont(_fontBytes(file));
    }
    await roboto.load();
  }
  final icons = FontLoader('MaterialIcons');
  icons.addFont(_fontBytes('materialicons-regular.otf'));
  await icons.load();
}

Future<void> _tapNav(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

UserProgress _sampleProgress() => UserProgress(
      completedTopicIds: const {
        'introductions',
        'requesting_person',
        'booking_appointment',
      },
      learnedPhraseIds: const {
        'p_intro_1',
        'p_intro_2',
        'p_intro_3',
        'p_book_1',
        'p_book_2',
      },
      bookmarkedPhraseIds: const {'p_intro_4', 'p_hold_1'},
      topicNotes: const {
        'introductions': 'Smile before answering and slow down when confirming names.',
        'workplace': 'Always explain why a caller is placed on hold.',
      },
      practiceHistory: const [
        PracticeRecord(
          topicId: 'introductions',
          topicTitle: 'Answering & Introducing Yourself',
          correctCount: 3,
          totalCount: 3,
          completedAtIso: '2026-12-20T10:00:00.000Z',
        ),
        PracticeRecord(
          topicId: 'requesting_person',
          topicTitle: 'Asking for Someone Politely',
          correctCount: 2,
          totalCount: 3,
          completedAtIso: '2026-12-19T15:30:00.000Z',
        ),
        PracticeRecord(
          topicId: 'booking_appointment',
          topicTitle: 'Booking an Appointment',
          correctCount: 2,
          totalCount: 3,
          completedAtIso: '2026-12-18T09:15:00.000Z',
        ),
      ],
    );

Future<void> _capture(
  WidgetTester tester,
  Widget app,
  String name, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: app));
  await tester.pumpAndSettle();
  await expectLater(
    find.byKey(key),
    matchesGoldenFile('visual/$name.png'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('capture home light', (tester) async {
    await _capture(
      tester,
      CalloraLangApp(store: InMemoryProgressStore(_sampleProgress())),
      '01-home-light',
    );
  });

  testWidgets('capture home dark', (tester) async {
    await _capture(
      tester,
      CalloraLangApp(
        store: InMemoryProgressStore(
          _sampleProgress().copyWith(themeModeName: 'dark'),
        ),
      ),
      '02-home-dark',
    );
  });

  testWidgets('capture topics', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: CalloraLangApp(store: InMemoryProgressStore(_sampleProgress())),
      ),
    );
    await tester.pumpAndSettle();
    await _tapNav(tester, 'Topics');
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('visual/03-topics.png'),
    );
  });

  testWidgets('capture practice', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: CalloraLangApp(store: InMemoryProgressStore(_sampleProgress())),
      ),
    );
    await tester.pumpAndSettle();
    await _tapNav(tester, 'Practice');
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('visual/04-practice.png'),
    );
  });

  testWidgets('capture progress light', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: CalloraLangApp(store: InMemoryProgressStore(_sampleProgress())),
      ),
    );
    await tester.pumpAndSettle();
    await _tapNav(tester, 'Progress');
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('visual/05-progress-light.png'),
    );
  });

  testWidgets('capture topic detail', (tester) async {
    final repository = ProgressRepository(
      store: InMemoryProgressStore(_sampleProgress()),
    );
    await repository.load();
    final topic = findTopicById('introductions')!;
    await _capture(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: TopicDetailScreen(repository: repository, topic: topic),
      ),
      '06-topic-detail',
    );
  });

  testWidgets('capture topic detail scrolled', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repository = ProgressRepository(
      store: InMemoryProgressStore(_sampleProgress()),
    );
    await repository.load();
    final topic = findTopicById('introductions')!;
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: TopicDetailScreen(repository: repository, topic: topic),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('visual/07-topic-detail-scrolled.png'),
    );
  });

  testWidgets('capture simulator', (tester) async {
    final repository = ProgressRepository(
      store: InMemoryProgressStore(_sampleProgress()),
    );
    await repository.load();
    final topic = findTopicById('introductions')!;
    await _capture(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: CallSimulatorScreen(repository: repository, topic: topic),
      ),
      '08-simulator',
    );
  });

  testWidgets('capture progress dark scrolled', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: CalloraLangApp(
          store: InMemoryProgressStore(
            _sampleProgress().copyWith(themeModeName: 'dark'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tapNav(tester, 'Progress');
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('visual/09-progress-dark-scrolled.png'),
    );
  });
}
