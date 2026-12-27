import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../models/topic_models.dart';
import '../services/auth_service.dart';
import '../services/conversation_ai_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import 'beginner_qa_screen.dart';
import 'call_simulator_screen.dart';
import 'conversation_history_screen.dart';
import 'home_screen.dart';
import 'practice_screen.dart';
import 'profile_settings_screen.dart';
import 'progress_screen.dart';
import 'speaking_practice_screen.dart';
import 'streak_screen.dart';
import 'topic_detail_screen.dart';
import 'topics_screen.dart';
import 'vocabulary_screen.dart';
import 'voice_conversation_screen.dart';

/// Main 5-tab Material 3 navigation shell for CalloraLang.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.repository,
    required this.authService,
    required this.ttsController,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ProgressRepository repository;
  final AuthService authService;
  final TtsController ttsController;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = _initialTabIndex();
  final String? _pendingTopicId = _initialTopicId();
  final String? _pendingSimulatorTopicId = _initialSimulatorTopicId();
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    final simulatorTopicId = _pendingSimulatorTopicId ?? _pendingTopicId;
    if (simulatorTopicId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final topic = findTopicById(simulatorTopicId);
      if (topic == null) return;
      if (_pendingSimulatorTopicId != null) {
        _openSimulator(topic);
      } else {
        _openTopic(topic);
      }
    });
  }

  static int _initialTabIndex() {
    if (!kIsWeb) return 0;
    return switch (Uri.base.queryParameters['tab']) {
      'voice' => 1,
      'practice' => 2,
      'topics' => 3,
      'progress' => 4,
      _ => 0,
    };
  }

  static String? _initialTopicId() {
    if (!kIsWeb) return null;
    final topicId = Uri.base.queryParameters['topic'] ?? '';
    return topicId.isEmpty ? null : topicId;
  }

  static String? _initialSimulatorTopicId() {
    if (!kIsWeb) return null;
    final topicId = Uri.base.queryParameters['sim'] ?? '';
    return topicId.isEmpty ? null : topicId;
  }

  Future<void> _pushGuarded(Widget screen) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen),
      );
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _openSimulator(ConversationTopic topic) {
    return _pushGuarded(
      CallSimulatorScreen(
        repository: widget.repository,
        topic: topic,
      ),
    );
  }

  Future<void> _openTopic(ConversationTopic topic) {
    return _pushGuarded(
      TopicDetailScreen(
        repository: widget.repository,
        topic: topic,
        ttsController: widget.ttsController,
      ),
    );
  }

  Future<void> _openAiScenario(AiScenario scenario) {
    return _pushGuarded(
      VoiceConversationScreen(
        repository: widget.repository,
        ttsController: widget.ttsController,
        scenario: scenario,
      ),
    );
  }

  Future<void> _openVocabulary([VocabularyTab tab = VocabularyTab.words]) {
    return _pushGuarded(
      VocabularyScreen(
        repository: widget.repository,
        ttsController: widget.ttsController,
        initialTab: tab,
      ),
    );
  }

  Future<void> _openBeginnerQa() {
    return _pushGuarded(
      BeginnerQaScreen(
        repository: widget.repository,
        ttsController: widget.ttsController,
      ),
    );
  }

  Future<void> _openSpeakingPractice() {
    final targets = allCurriculumPhrases
        .map(
          (p) => SpeakingTarget(
            id: p.id,
            text: p.phrase,
            contextLabel: findTopicById(p.topicId)?.title ?? 'Telephone Practice',
            meaning: p.meaning,
          ),
        )
        .toList();
    return _pushGuarded(
      SpeakingPracticeScreen(
        repository: widget.repository,
        ttsController: widget.ttsController,
        targets: targets,
      ),
    );
  }

  Future<void> _openHistory() {
    return _pushGuarded(
      ConversationHistoryScreen(
        repository: widget.repository,
        ttsController: widget.ttsController,
      ),
    );
  }

  Future<void> _openProfileSettings() {
    return _pushGuarded(
      ProfileSettingsScreen(
        authService: widget.authService,
        repository: widget.repository,
        ttsController: widget.ttsController,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    );
  }

  Future<void> _openStreak() {
    return _pushGuarded(StreakScreen(repository: widget.repository));
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _toggleLightDark() {
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final currentlyDark = widget.themeMode == ThemeMode.dark ||
        (widget.themeMode == ThemeMode.system && platformDark);
    widget.onThemeModeChanged(
      currentlyDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.repository, widget.authService]),
      builder: (context, _) {
        final platformDark =
            MediaQuery.platformBrightnessOf(context) == Brightness.dark;
        final isDark = widget.themeMode == ThemeMode.dark ||
            (widget.themeMode == ThemeMode.system && platformDark);
        final user = widget.authService.currentUser ?? AuthService.guestUser;

        const titles = [
          'CalloraLang',
          'Voice Studio',
          'Practice',
          'Topics',
          'Progress',
        ];
        final semantic = context.semanticColors;
        final colorScheme = Theme.of(context).colorScheme;

        final screens = [
          HomeScreen(
            repository: widget.repository,
            ttsController: widget.ttsController,
            userName: user.firstName,
            onOpenVoice: () => _selectTab(1),
            onExploreTopics: () => _selectTab(3),
            onStartPractice: () => _selectTab(2),
            onViewProgress: () => _selectTab(4),
            onOpenVocabulary: _openVocabulary,
            onOpenSpeakingPractice: _openSpeakingPractice,
            onOpenBeginnerQa: _openBeginnerQa,
            onOpenProfile: _openProfileSettings,
            onOpenStreak: _openStreak,
            onOpenTopic: _openTopic,
          ),
          VoiceConversationScreen(
            repository: widget.repository,
            ttsController: widget.ttsController,
            embeddedInTab: true,
          ),
          PracticeScreen(
            repository: widget.repository,
            ttsController: widget.ttsController,
            onOpenScenario: _openAiScenario,
            onOpenSpeakingPractice: _openSpeakingPractice,
            onOpenHistory: _openHistory,
          ),
          TopicsScreen(
            repository: widget.repository,
            onOpenTopic: _openTopic,
            onOpenVocabulary: _openVocabulary,
          ),
          ProgressScreen(
            repository: widget.repository,
            authService: widget.authService,
            ttsController: widget.ttsController,
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
            onOpenTopic: _openTopic,
            onStartSimulator: _openSimulator,
            onExploreTopics: () => _selectTab(3),
            onOpenProfile: _openProfileSettings,
            onOpenHistory: _openHistory,
            onOpenStreak: _openStreak,
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 18,
            title: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: semantic.cardBorder),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      'assets/images/calloralang_logo.png',
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      semanticLabel: 'CalloraLang logo',
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Text(titles[_selectedIndex]),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: semantic.cardBorder.withValues(alpha: 0.65),
              ),
            ),
            actions: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: semantic.cardBorder),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: isDark
                      ? 'Switch to light theme'
                      : 'Switch to dark theme',
                  onPressed: _toggleLightDark,
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    size: 19,
                    color: isDark ? semantic.caramel : semantic.milkChocolate,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Tooltip(
                  message: 'Profile & Settings',
                  child: InkWell(
                    key: const ValueKey('appbar_profile_button'),
                    onTap: _openProfileSettings,
                    borderRadius: BorderRadius.circular(99),
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: colorScheme.primaryContainer,
                      foregroundColor: colorScheme.onPrimaryContainer,
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: semantic.pageBackgroundGradient,
            ),
            child: IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: semantic.cardBorder, width: 1),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mic_none_rounded),
                  selectedIcon: Icon(Icons.mic_rounded),
                  label: 'Voice',
                ),
                NavigationDestination(
                  icon: Icon(Icons.phone_in_talk_outlined),
                  selectedIcon: Icon(Icons.phone_in_talk_rounded),
                  label: 'Practice',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Topics',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Progress',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
