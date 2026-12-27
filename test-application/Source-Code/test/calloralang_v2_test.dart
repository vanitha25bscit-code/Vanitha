import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calloralang/main.dart';
import 'package:calloralang/models/progress_models.dart';
import 'package:calloralang/screens/speaking_practice_screen.dart';
import 'package:calloralang/screens/vocabulary_screen.dart';
import 'package:calloralang/screens/voice_conversation_screen.dart';
import 'package:calloralang/services/auth_service.dart';
import 'package:calloralang/services/conversation_ai_service.dart';
import 'package:calloralang/services/progress_repository.dart';
import 'package:calloralang/services/voice_service.dart';

void main() {
  group('AuthService local auth', () {
    test('supports signup, duplicate guard, login, reset password, and logout',
        () async {
      final auth = AuthService(store: InMemoryAuthStore());
      await auth.load();
      expect(auth.isAuthenticated, isFalse);

      final signup = await auth.signUp(
        name: 'Priya Nair',
        email: 'priya@example.com',
        password: 'password123',
      );
      expect(signup.ok, isTrue);
      expect(auth.currentUser?.name, 'Priya Nair');
      expect(auth.currentUser?.initials, 'PN');

      final duplicate = await auth.signUp(
        name: 'Priya 2',
        email: 'priya@example.com',
        password: 'password123',
      );
      expect(duplicate.ok, isFalse);

      await auth.logout();
      expect(auth.isAuthenticated, isFalse);

      final badLogin = await auth.login(
        email: 'priya@example.com',
        password: 'wrongpassword',
      );
      expect(badLogin.ok, isFalse);

      final reset = await auth.resetPassword(
        email: 'priya@example.com',
        newPassword: 'newpassword1',
      );
      expect(reset.ok, isTrue);

      final goodLogin = await auth.login(
        email: 'priya@example.com',
        password: 'newpassword1',
      );
      expect(goodLogin.ok, isTrue);
      expect(auth.currentUser?.email, 'priya@example.com');
    });
  });

  group('PhraseMatcher', () {
    test('compares recognized words against target phrase accurately', () {
      final strong = PhraseMatcher.compare(
        targetPhrase: 'Good morning, how may I help you?',
        spokenText: 'good morning how may i help you',
      );
      expect(strong.matchPercent, 100);
      expect(strong.missingWords, isEmpty);
      expect(strong.isStrongMatch, isTrue);

      final partial = PhraseMatcher.compare(
        targetPhrase: 'May I put you on hold',
        spokenText: 'may i hold',
      );
      expect(partial.matchPercent, 50);
      expect(partial.missingWords, containsAll(['put', 'you', 'on']));
    });
  });

  group('ConversationAiService', () {
    test('provides all required scenarios and contextual responses', () {
      expect(ConversationAiService.scenarios.length, greaterThanOrEqualTo(6));
      final ids = ConversationAiService.scenarios.map((s) => s.id).toSet();
      expect(
        ids,
        containsAll([
          'job_interview',
          'office_conversation',
          'telephone_conversation',
          'shopping_conversation',
          'college_conversation',
          'daily_life_conversation',
        ]),
      );

      final reply = ConversationAiService.respond(
        scenarioId: 'shopping_conversation',
        userMessage: 'How much is the price with discount?',
        turnIndex: 1,
      );
      expect(reply.reply, contains('discount'));
      expect(reply.coachingTip, isNotEmpty);

      final bye = ConversationAiService.respond(
        scenarioId: ConversationAiService.freeVoiceScenarioId,
        userMessage: 'Thank you, goodbye!',
        turnIndex: 2,
      );
      expect(bye.reply.toLowerCase(), contains('goodbye'));
    });
  });

  group('UserProgress v2 backwards compatibility', () {
    test('JSON round trip preserves new voice, vocab, and history fields', () {
      final session = ConversationSession(
        id: 'conv_1',
        scenarioId: 'job_interview',
        title: 'Job Interview',
        updatedAtIso: '2026-12-23T10:00:00.000Z',
        messages: const [
          ChatMessage(
            isUser: false,
            text: 'Tell me about yourself.',
            timestampIso: '2026-12-23T10:00:00.000Z',
          ),
          ChatMessage(
            isUser: true,
            text: 'I am a college student.',
            timestampIso: '2026-12-23T10:01:00.000Z',
          ),
        ],
      );

      final progress = UserProgress(
        completedTopicIds: const {'introductions'},
        practicedPhraseIds: const {'p_intro_1'},
        learnedWordIds: const {'w_articulate'},
        bookmarkedWordIds: const {'w_confirm'},
        conversationHistory: [session],
        themeModeName: 'dark',
        speechRate: 0.42,
      );

      expect(UserProgress.fromJson(progress.toJson()), progress);

      // Legacy v1 payload without new keys loads safely with defaults.
      final legacy = UserProgress.fromJson({
        'completedTopicIds': ['introductions'],
        'themeModeName': 'light',
      });
      expect(legacy.practicedPhraseIds, isEmpty);
      expect(legacy.learnedWordIds, isEmpty);
      expect(legacy.conversationHistory, isEmpty);
      expect(legacy.speechRate, 0.48);
    });
  });

  testWidgets('WelcomeScreen navigates to Login and Guest enters dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      CalloraLangApp(
        store: InMemoryProgressStore(),
        authStore: InMemoryAuthStore(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CalloraLang'), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome_login_button')), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome_signup_button')), findsOneWidget);

    final guestBtn = find.byKey(const ValueKey('welcome_guest_button'));
    await tester.ensureVisible(guestBtn);
    await tester.pumpAndSettle();
    await tester.tap(guestBtn);
    await tester.pumpAndSettle();

    expect(find.text('Learning Categories'), findsOneWidget);
  });

  testWidgets('VoiceConversationScreen sends message and persists history',
      (WidgetTester tester) async {
    final repo = ProgressRepository(store: InMemoryProgressStore());
    await repo.load();
    final tts = TtsController();
    addTearDown(tts.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: VoiceConversationScreen(
          repository: repo,
          ttsController: tts,
          scenario: ConversationAiService.scenarios.first,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('voice_message_input')),
      'I am a final-year student building apps.',
    );
    await tester.tap(find.byKey(const ValueKey('voice_send_button')));
    await tester.pumpAndSettle();

    expect(find.text('I am a final-year student building apps.'), findsOneWidget);
    expect(repo.state.conversationHistory.length, 1);
    expect(repo.state.conversationHistory.first.userTurnCount, 1);
  });

  testWidgets('SpeakingPracticeScreen records completed drill',
      (WidgetTester tester) async {
    final repo = ProgressRepository(store: InMemoryProgressStore());
    await repo.load();
    final tts = TtsController();
    addTearDown(tts.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: SpeakingPracticeScreen(
          repository: repo,
          ttsController: tts,
          targets: const [
            SpeakingTarget(
              id: 'p_test_1',
              text: 'Good morning, how may I help you?',
              contextLabel: 'Telephone Opener',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final markBtn = find.byKey(const ValueKey('speaking_mark_button'));
    await tester.scrollUntilVisible(markBtn, 250);
    await tester.ensureVisible(markBtn);
    await tester.pumpAndSettle();
    await tester.tap(markBtn);
    await tester.pumpAndSettle();

    expect(repo.state.isPhrasePracticed('p_test_1'), isTrue);
  });

  testWidgets('VocabularyScreen switches tabs and marks word learned',
      (WidgetTester tester) async {
    final repo = ProgressRepository(store: InMemoryProgressStore());
    await repo.load();
    final tts = TtsController();
    addTearDown(tts.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: VocabularyScreen(
          repository: repo,
          ttsController: tts,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Articulate'), findsOneWidget);
    await tester.tap(find.text('Learn').first);
    await tester.pumpAndSettle();
    expect(repo.state.isWordLearned('w_articulate'), isTrue);

    await tester.tap(find.text('Common Sentences'));
    await tester.pumpAndSettle();
    expect(find.text('Common English Sentences'), findsOneWidget);
  });
}
