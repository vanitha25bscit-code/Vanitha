import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calloralang/main.dart';
import 'package:calloralang/models/progress_models.dart';
import 'package:calloralang/screens/home_screen.dart';
import 'package:calloralang/screens/profile_settings_screen.dart';
import 'package:calloralang/services/auth_service.dart';
import 'package:calloralang/services/progress_repository.dart';
import 'package:calloralang/services/voice_service.dart';
import 'package:calloralang/theme/app_theme.dart';

class _FakeTtsController extends TtsController {
  bool failOnSpeak = false;
  bool speaking = false;
  bool stopCalled = false;
  String? spokenText;
  double? lastRate;

  @override
  TtsPlaybackState get state => failOnSpeak
      ? TtsPlaybackState.error
      : speaking
      ? TtsPlaybackState.speaking
      : TtsPlaybackState.idle;

  @override
  bool get isSpeaking => speaking;
  @override
  bool get isLoading => false;
  @override
  bool get isPaused => false;
  @override
  String? get errorMessage => failOnSpeak ? 'Audio test failed.' : null;
  @override
  String? get activeId => speaking ? 'settings_voice_test' : null;

  @override
  Future<void> setSpeechRate(double rate) async {
    lastRate = rate;
    notifyListeners();
  }

  @override
  Future<void> speak(String text, {String? id, double? rate}) async {
    spokenText = text;
    if (rate != null) lastRate = rate;
    speaking = !failOnSpeak;
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    stopCalled = true;
    speaking = false;
    notifyListeners();
  }
}

class _ProfileHost extends StatefulWidget {
  const _ProfileHost({
    required this.authService,
    required this.repository,
    required this.ttsController,
    this.initialThemeMode = ThemeMode.light,
  });

  final AuthService authService;
  final ProgressRepository repository;
  final TtsController ttsController;
  final ThemeMode initialThemeMode;

  @override
  State<_ProfileHost> createState() => _ProfileHostState();
}

class _ProfileHostState extends State<_ProfileHost> {
  late ThemeMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialThemeMode;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _mode,
      home: ProfileSettingsScreen(
        authService: widget.authService,
        repository: widget.repository,
        ttsController: widget.ttsController,
        themeMode: _mode,
        onThemeModeChanged: (mode) => setState(() => _mode = mode),
      ),
    );
  }
}

Finder _verticalScrollable() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable &&
        (widget.axisDirection == AxisDirection.down ||
            widget.axisDirection == AxisDirection.up),
  );
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: _verticalScrollable().first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<AuthService> _registeredAuth({
  String name = 'Priya Nair',
  String email = 'priya@example.com',
  String password = 'password123',
}) async {
  final auth = AuthService(store: InMemoryAuthStore());
  await auth.load();
  final result = await auth.signUp(
    name: name,
    email: email,
    password: password,
  );
  expect(result.ok, isTrue);
  return auth;
}

Future<AuthService> _guestAuth([InMemoryAuthStore? store]) async {
  final auth = AuthService(store: store ?? InMemoryAuthStore());
  await auth.load();
  await auth.continueAsGuest();
  return auth;
}

Future<void> _pumpProfile(
  WidgetTester tester, {
  required AuthService auth,
  required ProgressRepository repository,
  required TtsController tts,
  ThemeMode initialThemeMode = ThemeMode.light,
}) async {
  await tester.pumpWidget(
    _ProfileHost(
      authService: auth,
      repository: repository,
      ttsController: tts,
      initialThemeMode: initialThemeMode,
    ),
  );
  await tester.pumpAndSettle();
}

ConversationSession _savedConversation() {
  return ConversationSession(
    id: 'conv_settings_1',
    scenarioId: 'telephone_conversation',
    title: 'Telephone Conversation',
    updatedAtIso: '2026-12-27T10:00:00.000Z',
    messages: const [
      ChatMessage(
        isUser: false,
        text: 'Good morning, how may I help you?',
        timestampIso: '2026-12-27T10:00:00.000Z',
      ),
      ChatMessage(
        isUser: true,
        text: 'I would like to book an appointment.',
        timestampIso: '2026-12-27T10:00:05.000Z',
      ),
    ],
  );
}

void main() {
  group('daily goal settings', () {
    test('presets map to targets and survive JSON and clearing', () {
      const light = UserProgress(dailyGoalName: 'light');
      expect(light.dailyTopicGoal, 1);
      expect(light.dailyWordGoal, 2);
      expect(light.dailySpeakingGoal, 1);

      const regular = UserProgress(dailyGoalName: 'regular');
      expect(regular.dailyTopicGoal, 1);
      expect(regular.dailyWordGoal, 3);
      expect(regular.dailySpeakingGoal, 2);

      const focused = UserProgress(
        dailyGoalName: 'focused',
        themeModeName: 'dark',
        speechRate: 0.66,
      );
      expect(focused.dailyTopicGoal, 2);
      expect(focused.dailyWordGoal, 5);
      expect(focused.dailySpeakingGoal, 3);
      expect(UserProgress.fromJson(focused.toJson()), focused);
      expect(
        UserProgress.fromJson({'dailyGoalName': 'impossible'}).dailyGoalName,
        'regular',
      );

      final cleared = UserProgress(
        dailyGoalName: 'light',
        themeModeName: 'dark',
        speechRate: 0.66,
        completedTopicIds: const {'introductions'},
        learnedWordIds: const {'w_articulate'},
        writingScores: const {'writing_voicemail': 90},
        studyDates: const {'2026-12-27'},
      ).clearLearnerData();
      expect(cleared.completedTopicIds, isEmpty);
      expect(cleared.learnedWordIds, isEmpty);
      expect(cleared.writingScores, isEmpty);
      expect(cleared.studyDates, isEmpty);
      expect(cleared.dailyGoalName, 'light');
      expect(cleared.themeModeName, 'dark');
      expect(cleared.speechRate, 0.66);
    });

    test('repository persists daily goal and ignores invalid values', () async {
      final store = InMemoryProgressStore();
      final repository = ProgressRepository(store: store);
      await repository.load();
      addTearDown(repository.dispose);

      await repository.setDailyGoalName('focused');
      expect(repository.state.dailyGoalName, 'focused');
      expect((await store.load()).dailyGoalName, 'focused');

      await repository.setDailyGoalName('not-a-goal');
      expect(repository.state.dailyGoalName, 'focused');
      expect((await store.load()).dailyGoalName, 'focused');
    });
  });

  group('profile account service', () {
    test(
      'guest name validates, persists, and reloads from local store',
      () async {
        final store = InMemoryAuthStore();
        final auth = AuthService(store: store);
        await auth.load();
        await auth.continueAsGuest();
        expect(auth.currentUser?.isGuest, isTrue);
        expect(auth.currentUser?.name, 'Guest Learner');

        final invalid = await auth.updateProfileName('A');
        expect(invalid.ok, isFalse);
        expect(invalid.message, contains('at least 2 characters'));

        final saved = await auth.updateProfileName('  Maya Guest  ');
        expect(saved.ok, isTrue);
        expect(auth.currentUser?.name, 'Maya Guest');
        expect((await store.load()).guestName, 'Maya Guest');

        final reloaded = AuthService(store: store);
        await reloaded.load();
        expect(reloaded.currentUser?.isGuest, isTrue);
        expect(reloaded.currentUser?.name, 'Maya Guest');
      },
    );

    test('registered rename and password change enforce credentials', () async {
      final store = InMemoryAuthStore();
      final auth = AuthService(store: store);
      await auth.load();
      await auth.signUp(
        name: 'Priya Nair',
        email: 'priya@example.com',
        password: 'password123',
      );

      final renamed = await auth.updateProfileName('Priya Menon');
      expect(renamed.ok, isTrue);
      expect(auth.currentUser?.name, 'Priya Menon');

      final wrongCurrent = await auth.changePassword(
        currentPassword: 'wrongpass',
        newPassword: 'newpass123',
      );
      expect(wrongCurrent.ok, isFalse);
      expect(wrongCurrent.message, contains('incorrect'));

      final shortNew = await auth.changePassword(
        currentPassword: 'password123',
        newPassword: '123',
      );
      expect(shortNew.ok, isFalse);
      expect(shortNew.message, contains('at least 6 characters'));

      final changed = await auth.changePassword(
        currentPassword: 'password123',
        newPassword: 'newpass123',
      );
      expect(changed.ok, isTrue);
      final login = await auth.login(
        email: 'priya@example.com',
        password: 'newpass123',
      );
      expect(login.ok, isTrue);
    });
  });

  testWidgets(
    'registered account shows details, edits name, and changes password',
    (WidgetTester tester) async {
      final auth = await _registeredAuth();
      addTearDown(auth.dispose);
      final repository = ProgressRepository(store: InMemoryProgressStore());
      await repository.load();
      addTearDown(repository.dispose);
      final tts = _FakeTtsController();
      addTearDown(tts.dispose);

      await _pumpProfile(tester, auth: auth, repository: repository, tts: tts);

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('settings_profile_name')))
            .data,
        'Priya Nair',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('settings_account_name')))
            .data,
        'Priya Nair',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('settings_account_email')))
            .data,
        'priya@example.com',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('settings_account_type')))
            .data,
        contains('Local account'),
      );
      expect(
        find.byKey(const ValueKey('settings_change_password_button')),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('settings_edit_profile_button')),
      );
      expect(find.text('Edit Profile Name'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('settings_edit_name_field')),
        'A',
      );
      await tester.tap(find.byKey(const ValueKey('settings_edit_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Name must be at least 2 characters.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('settings_edit_name_field')),
        'Priya Menon',
      );
      await tester.tap(find.byKey(const ValueKey('settings_edit_save_button')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('settings_profile_name')))
            .data,
        'Priya Menon',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('settings_account_name')))
            .data,
        'Priya Menon',
      );
      expect(auth.currentUser?.name, 'Priya Menon');

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('settings_change_password_button')),
      );
      expect(find.text('Change Password'), findsWidgets);
      await tester.enterText(
        find.byKey(const ValueKey('settings_current_password_field')),
        'wrongpass',
      );
      await tester.enterText(
        find.byKey(const ValueKey('settings_new_password_field')),
        'newpass123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('settings_confirm_password_field')),
        'newpass123',
      );
      await tester.tap(
        find.byKey(const ValueKey('settings_password_save_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Current password is incorrect.'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('settings_change_password_button')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('settings_current_password_field')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('settings_new_password_field')),
        'newpass123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('settings_confirm_password_field')),
        'different123',
      );
      await tester.tap(
        find.byKey(const ValueKey('settings_password_save_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('settings_confirm_password_field')),
        'newpass123',
      );
      await tester.tap(
        find.byKey(const ValueKey('settings_password_save_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Password changed successfully.'), findsOneWidget);
      final login = await auth.login(
        email: 'priya@example.com',
        password: 'newpass123',
      );
      expect(login.ok, isTrue);
    },
  );

  testWidgets('guest account displays details and can edit its profile name', (
    WidgetTester tester,
  ) async {
    final store = InMemoryAuthStore();
    final auth = await _guestAuth(store);
    addTearDown(auth.dispose);
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    addTearDown(repository.dispose);
    final tts = _FakeTtsController();
    addTearDown(tts.dispose);

    await _pumpProfile(tester, auth: auth, repository: repository, tts: tts);

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_profile_name')))
          .data,
      'Guest Learner',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_account_email')))
          .data,
      'Not linked (guest session)',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_account_type')))
          .data,
      contains('Guest mode'),
    );
    expect(
      find.byKey(const ValueKey('settings_change_password_button')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('settings_edit_profile_icon')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile Name'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('settings_edit_name_field')),
      'Maya Guest',
    );
    await tester.tap(find.byKey(const ValueKey('settings_edit_save_button')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_profile_name')))
          .data,
      'Maya Guest',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_account_name')))
          .data,
      'Maya Guest',
    );
    expect(auth.currentUser?.name, 'Maya Guest');
    expect((await store.load()).guestName, 'Maya Guest');

    await _scrollTo(
      tester,
      find.byKey(const ValueKey('settings_logout_button')),
    );
    expect(find.text('Exit Guest Mode / Sign In'), findsOneWidget);
  });

  testWidgets('appearance switch and segments update app theme and persist', (
    WidgetTester tester,
  ) async {
    final auth = await _guestAuth();
    addTearDown(auth.dispose);
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    addTearDown(repository.dispose);
    final tts = _FakeTtsController();
    addTearDown(tts.dispose);

    await _pumpProfile(
      tester,
      auth: auth,
      repository: repository,
      tts: tts,
      initialThemeMode: ThemeMode.light,
    );

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    final switchFinder = find.byKey(
      const ValueKey('settings_dark_mode_switch'),
    );
    await _scrollTo(tester, switchFinder);
    final switchControl = find.descendant(
      of: switchFinder,
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(switchControl).value, isFalse);

    await tester.tap(switchControl);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(repository.state.themeModeName, 'dark');
    expect(tester.widget<Switch>(switchControl).value, isTrue);

    await tester.tap(switchControl);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    expect(repository.state.themeModeName, 'light');
    expect(tester.widget<Switch>(switchControl).value, isFalse);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_theme_dark_label')),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(repository.state.themeModeName, 'dark');

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_theme_system_label')),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    expect(repository.state.themeModeName, 'system');

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_theme_light_label')),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    expect(repository.state.themeModeName, 'light');
  });

  testWidgets('daily goal segments persist and update displayed targets', (
    WidgetTester tester,
  ) async {
    final auth = await _guestAuth();
    addTearDown(auth.dispose);
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    addTearDown(repository.dispose);
    final tts = _FakeTtsController();
    addTearDown(tts.dispose);

    await _pumpProfile(tester, auth: auth, repository: repository, tts: tts);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_goal_focused_label')),
    );
    expect(repository.state.dailyGoalName, 'focused');
    expect(
      find.text('2 topics · 5 new words · 3 speaking drills per day'),
      findsOneWidget,
    );

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_goal_light_label')),
    );
    expect(repository.state.dailyGoalName, 'light');
    expect(
      find.text('1 topic · 2 new words · 1 speaking drill per day'),
      findsOneWidget,
    );
  });

  testWidgets('Home dashboard uses the selected daily goal targets', (
    WidgetTester tester,
  ) async {
    final repository = ProgressRepository(
      store: InMemoryProgressStore(
        const UserProgress(dailyGoalName: 'focused'),
      ),
    );
    await repository.load();
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: HomeScreen(
            repository: repository,
            onExploreTopics: () {},
            onStartPractice: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Daily Goals'),
      300,
      scrollable: _verticalScrollable().first,
    );
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
  });

  testWidgets('voice slider, test, stop, reset, and error feedback work', (
    WidgetTester tester,
  ) async {
    final auth = await _guestAuth();
    addTearDown(auth.dispose);
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    addTearDown(repository.dispose);
    final tts = _FakeTtsController();
    addTearDown(tts.dispose);

    await _pumpProfile(tester, auth: auth, repository: repository, tts: tts);

    final sliderFinder = find.byKey(
      const ValueKey('settings_speech_rate_slider'),
    );
    await _scrollTo(tester, sliderFinder);
    final slider = tester.widget<Slider>(sliderFinder);
    expect(slider.value, 0.48);
    slider.onChanged!(0.68);
    await tester.pumpAndSettle();
    expect(tts.lastRate, closeTo(0.68, 0.001));
    expect(repository.state.speechRate, closeTo(0.68, 0.001));

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_test_voice_button')),
    );
    expect(tts.spokenText, contains('Welcome to CalloraLang'));
    expect(
      find.byKey(const ValueKey('settings_stop_voice_button')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('settings_stop_voice_button')));
    await tester.pumpAndSettle();
    expect(tts.stopCalled, isTrue);
    expect(
      find.byKey(const ValueKey('settings_stop_voice_button')),
      findsNothing,
    );

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_voice_reset_button')),
    );
    expect(repository.state.speechRate, closeTo(0.48, 0.001));
    expect(tts.lastRate, closeTo(0.48, 0.001));
    expect(find.text('Voice speed reset to Natural.'), findsOneWidget);

    tts.failOnSpeak = true;
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings_test_voice_button')),
    );
    expect(find.text('Audio test failed.'), findsOneWidget);
  });

  testWidgets(
    'clear conversation history dialogs, cancels, clears, and handles empty',
    (WidgetTester tester) async {
      final auth = await _guestAuth();
      addTearDown(auth.dispose);
      final repository = ProgressRepository(
        store: InMemoryProgressStore(
          UserProgress(conversationHistory: [_savedConversation()]),
        ),
      );
      await repository.load();
      addTearDown(repository.dispose);
      final tts = _FakeTtsController();
      addTearDown(tts.dispose);

      await _pumpProfile(tester, auth: auth, repository: repository, tts: tts);

      final clearTile = find.byKey(
        const ValueKey('settings_clear_history_tile'),
      );
      await _tapVisible(tester, clearTile);
      expect(find.text('Clear conversation history?'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('settings_clear_history_cancel_button')),
      );
      await tester.pumpAndSettle();
      expect(repository.state.conversationSessionsCount, 1);

      await _tapVisible(tester, clearTile);
      await tester.tap(
        find.byKey(const ValueKey('settings_clear_history_confirm_button')),
      );
      await tester.pumpAndSettle();
      expect(repository.state.conversationSessionsCount, 0);
      expect(find.text('Conversation history cleared.'), findsOneWidget);

      await _tapVisible(tester, clearTile);
      expect(find.text('No conversation history to clear.'), findsOneWidget);
      expect(find.text('Clear conversation history?'), findsNothing);
    },
  );

  testWidgets(
    'reset progress confirms, clears learner data, and keeps settings',
    (WidgetTester tester) async {
      final auth = await _guestAuth();
      addTearDown(auth.dispose);
      final initial = UserProgress(
        completedTopicIds: const {'introductions'},
        learnedPhraseIds: const {'p_intro_1'},
        bookmarkedPhraseIds: const {'p_intro_2'},
        practicedPhraseIds: const {'p_intro_3'},
        learnedWordIds: const {'w_articulate'},
        bookmarkedWordIds: const {'w_confirm'},
        topicNotes: const {'introductions': 'Speak clearly.'},
        practiceHistory: const [
          PracticeRecord(
            topicId: 'introductions',
            topicTitle: 'Answering & Introducing Yourself',
            correctCount: 3,
            totalCount: 3,
            completedAtIso: '2026-12-27T09:00:00.000Z',
          ),
        ],
        conversationHistory: [_savedConversation()],
        writingScores: const {'writing_voicemail': 88},
        studyDates: {'2026-12-27'},
        themeModeName: 'dark',
        speechRate: 0.68,
        dailyGoalName: 'focused',
      );
      final repository = ProgressRepository(
        store: InMemoryProgressStore(initial),
      );
      await repository.load();
      addTearDown(repository.dispose);
      final tts = _FakeTtsController();
      addTearDown(tts.dispose);

      await _pumpProfile(
        tester,
        auth: auth,
        repository: repository,
        tts: tts,
        initialThemeMode: ThemeMode.dark,
      );

      final resetTile = find.byKey(
        const ValueKey('settings_reset_progress_tile'),
      );
      await _tapVisible(tester, resetTile);
      expect(find.text('Reset learning progress?'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('settings_reset_progress_cancel_button')),
      );
      await tester.pumpAndSettle();
      expect(repository.state.completedTopicIds, {'introductions'});

      await _tapVisible(tester, resetTile);
      await tester.tap(
        find.byKey(const ValueKey('settings_reset_progress_confirm_button')),
      );
      await tester.pumpAndSettle();

      final state = repository.state;
      expect(state.completedTopicIds, isEmpty);
      expect(state.learnedPhraseIds, isEmpty);
      expect(state.bookmarkedPhraseIds, isEmpty);
      expect(state.practicedPhraseIds, isEmpty);
      expect(state.learnedWordIds, isEmpty);
      expect(state.bookmarkedWordIds, isEmpty);
      expect(state.topicNotes, isEmpty);
      expect(state.practiceHistory, isEmpty);
      expect(state.conversationHistory, isEmpty);
      expect(state.writingScores, isEmpty);
      expect(state.studyDates, isEmpty);
      expect(state.themeModeName, 'dark');
      expect(state.speechRate, 0.68);
      expect(state.dailyGoalName, 'focused');
      expect(
        find.text('Learning progress reset. App settings were kept.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('sign out confirms and returns to the previous route', (
    WidgetTester tester,
  ) async {
    final auth = await _registeredAuth();
    addTearDown(auth.dispose);
    final repository = ProgressRepository(store: InMemoryProgressStore());
    await repository.load();
    addTearDown(repository.dispose);
    final tts = _FakeTtsController();
    addTearDown(tts.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                key: const ValueKey('open_profile_route_button'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProfileSettingsScreen(
                        authService: auth,
                        repository: repository,
                        ttsController: tts,
                        themeMode: ThemeMode.light,
                        onThemeModeChanged: (_) {},
                      ),
                    ),
                  );
                },
                child: const Text('Open profile route'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open_profile_route_button')));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);

    final logoutButton = find.byKey(const ValueKey('settings_logout_button'));
    await _tapVisible(tester, logoutButton);
    expect(find.text('Sign out of CalloraLang?'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('settings_logout_cancel_button')),
    );
    await tester.pumpAndSettle();
    expect(auth.isAuthenticated, isTrue);
    expect(find.text('Profile & Settings'), findsOneWidget);

    await _tapVisible(tester, logoutButton);
    await tester.tap(
      find.byKey(const ValueKey('settings_logout_confirm_button')),
    );
    await tester.pumpAndSettle();
    expect(auth.isAuthenticated, isFalse);
    expect(find.text('Open profile route'), findsOneWidget);
    expect(tts.stopCalled, isTrue);
  });

  testWidgets(
    'app bar profile button opens settings and dark mode updates shell',
    (WidgetTester tester) async {
      final store = InMemoryProgressStore();
      await tester.pumpWidget(CalloraLangApp(store: store, startAsGuest: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('appbar_profile_button')));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Settings'), findsOneWidget);

      final switchFinder = find.byKey(
        const ValueKey('settings_dark_mode_switch'),
      );
      await _scrollTo(tester, switchFinder);
      await tester.tap(
        find.descendant(of: switchFinder, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      expect((await store.load()).themeModeName, 'dark');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    },
  );
}
