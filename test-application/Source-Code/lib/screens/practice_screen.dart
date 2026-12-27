import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../models/topic_models.dart';
import '../services/conversation_ai_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import 'call_simulator_screen.dart';
import 'english_quiz_screen.dart';
import 'flashcard_screen.dart';
import 'grammar_coach_screen.dart';
import 'interview_practice_screen.dart';
import 'listening_practice_screen.dart';
import 'shopping_conversations_screen.dart';
import 'speaking_practice_screen.dart';
import 'speech_to_text_screen.dart';
import 'voice_conversation_screen.dart';
import 'writing_practice_screen.dart';

/// Practice Hub featuring all 6 AI Conversation Practice scenarios,
/// Pronunciation/Speaking Practice, and Interactive Call Simulator drills.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.repository,
    this.ttsController,
    this.onOpenScenario,
    this.onOpenSpeakingPractice,
    this.onOpenHistory,
  });

  final ProgressRepository repository;
  final TtsController? ttsController;
  final ValueChanged<AiScenario>? onOpenScenario;
  final VoidCallback? onOpenSpeakingPractice;
  final VoidCallback? onOpenHistory;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isOpening = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pushGuarded(Widget screen) async {
    if (_isOpening || !mounted) return;
    _isOpening = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen),
      );
    } finally {
      _isOpening = false;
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

  void _openScenario(AiScenario scenario) {
    if (widget.onOpenScenario != null) {
      widget.onOpenScenario!(scenario);
      return;
    }
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      VoiceConversationScreen(
        repository: widget.repository,
        ttsController: tts,
        scenario: scenario,
      ),
    );
  }

  void _openInterviewPractice() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      InterviewPracticeScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openShoppingConversations() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      ShoppingConversationsScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openSpeechToText() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      SpeechToTextScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openGrammarCoach() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      GrammarCoachScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openListeningPractice() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      ListeningPracticeScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openEnglishQuiz() {
    _pushGuarded(EnglishQuizScreen(repository: widget.repository));
  }

  void _openFlashcards() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      FlashcardScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openWritingPractice() {
    final tts = widget.ttsController;
    if (tts == null) return;
    _pushGuarded(
      WritingPracticeScreen(
        repository: widget.repository,
        ttsController: tts,
      ),
    );
  }

  void _openSpeaking() {
    if (widget.onOpenSpeakingPractice != null) {
      widget.onOpenSpeakingPractice!();
      return;
    }
    final tts = widget.ttsController;
    if (tts == null) return;
    final targets = allCurriculumPhrases
        .map(
          (p) => SpeakingTarget(
            id: p.id,
            text: p.phrase,
            contextLabel:
                findTopicById(p.topicId)?.title ?? 'Telephone Practice',
            meaning: p.meaning,
          ),
        )
        .toList();
    _pushGuarded(
      SpeakingPracticeScreen(
        repository: widget.repository,
        ttsController: tts,
        targets: targets,
      ),
    );
  }

  IconData _iconForScenario(String key) {
    return switch (key) {
      'interview' => Icons.badge_outlined,
      'office' => Icons.business_center_outlined,
      'telephone' => Icons.phone_in_talk_rounded,
      'shopping' => Icons.shopping_bag_outlined,
      'college' => Icons.school_outlined,
      'daily' => Icons.coffee_outlined,
      _ => Icons.forum_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final semantic = context.semanticColors;
        final progress = widget.repository.state;
        final query = _searchController.text.trim().toLowerCase();
        final aiScenarios = query.isEmpty
            ? ConversationAiService.scenarios
            : ConversationAiService.scenarios.where((s) {
                return s.title.toLowerCase().contains(query) ||
                    s.subtitle.toLowerCase().contains(query) ||
                    s.roleLabel.toLowerCase().contains(query) ||
                    s.difficulty.toLowerCase().contains(query);
              }).toList();
        final scenarios = curriculumTopics.where((t) {
          if (!t.hasPractice) return false;
          if (query.isEmpty) return true;
          return t.title.toLowerCase().contains(query) ||
              t.overview.toLowerCase().contains(query) ||
              t.difficulty.toLowerCase().contains(query);
        }).toList();
        final recent = progress.practiceHistory.take(3).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            TextField(
              key: const ValueKey('practice_search_field'),
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search topics, calls, or conversations...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: semantic.royalBlue,
                ),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded, size: 19),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
            const SizedBox(height: 16),
            if (query.isEmpty)
              GradientHeroBanner(
                gradient: semantic.practiceGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.headset_mic_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Interactive Call Simulator',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Practice AI roleplay scenarios, speaking drills, and guided telephone simulations offline.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.87),
                        height: 1.46,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        HeroBadgePill(
                          icon: Icons.psychology_outlined,
                          label: '${ConversationAiService.scenarios.length} AI SCENARIOS',
                        ),
                        HeroBadgePill(
                          icon: Icons.quiz_outlined,
                          label: '$totalPracticePrompts PROMPTS',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            if (query.isEmpty) const SizedBox(height: 22),
            if (query.isNotEmpty && aiScenarios.isEmpty && scenarios.isEmpty) ...[
              const SizedBox(height: 8),
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 36,
                      color: semantic.textMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No matching topics or conversations found.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      child: const Text('Clear search'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Pronunciation Practice highlight card
            PremiumSurfaceCard(
              accentColor: semantic.coral,
              padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
              onTap: _openSpeaking,
              child: Row(
                children: [
                  AccentIconBadge(
                    icon: Icons.mic_rounded,
                    color: semantic.coral,
                    backgroundColor: semantic.coralContainer,
                    size: 46,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pronunciation & Speaking Practice',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Listen via TTS, speak into your mic, and review word-match feedback. (${progress.practicedPhrasesCount} done)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, color: semantic.coral),
                ],
              ),
            ),
            if (widget.ttsController != null) ...[
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_interview_card'),
                accentColor: semantic.milkChocolate,
                padding: const EdgeInsets.all(16),
                onTap: _openInterviewPractice,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.badge_outlined,
                      color: semantic.milkChocolate,
                      backgroundColor: semantic.infoContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Interview Practice',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '8 real-life interview questions with spoken model answers & mic practice.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.milkChocolate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_shopping_card'),
                accentColor: semantic.coral,
                padding: const EdgeInsets.all(16),
                onTap: _openShoppingConversations,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.shopping_bag_outlined,
                      color: semantic.coral,
                      backgroundColor: semantic.coralContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shopping Conversations',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '6 polite retail dialogues for clothing, groceries, checkout & returns.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.coral,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_stt_card'),
                accentColor: semantic.teal,
                padding: const EdgeInsets.all(16),
                onTap: _openSpeechToText,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.keyboard_voice_outlined,
                      color: semantic.teal,
                      backgroundColor: semantic.successContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Speech to Text',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Speak naturally and convert your English voice into editable text.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.teal,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_grammar_card'),
                accentColor: semantic.caramel,
                padding: const EdgeInsets.all(16),
                onTap: _openGrammarCoach,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.spellcheck_rounded,
                      color: semantic.caramel,
                      backgroundColor: semantic.violetContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Grammar Coach',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Fix common mistakes with simple English explanations & audio.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.caramel,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_listening_card'),
                accentColor: semantic.milkChocolate,
                padding: const EdgeInsets.all(16),
                onTap: _openListeningPractice,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.headphones_rounded,
                      color: semantic.milkChocolate,
                      backgroundColor: semantic.infoContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Listening Practice',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '6 everyday audio clips with normal/slow speed & quiz checks.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.milkChocolate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_quiz_card'),
                accentColor: semantic.teal,
                padding: const EdgeInsets.all(16),
                onTap: _openEnglishQuiz,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.quiz_outlined,
                      color: semantic.teal,
                      backgroundColor: semantic.successContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'English Quizzes',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '10 grammar, vocabulary & speaking questions with instant scores.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.teal,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_flashcards_card'),
                accentColor: semantic.caramel,
                padding: const EdgeInsets.all(16),
                onTap: _openFlashcards,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.style_rounded,
                      color: semantic.caramel,
                      backgroundColor: semantic.violetContainer,
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Flashcards',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Flip cards for daily words, telephone phrases & saved items.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.caramel,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                key: const ValueKey('practice_writing_card'),
                accentColor: semantic.coral,
                padding: const EdgeInsets.all(16),
                onTap: _openWritingPractice,
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.drive_file_rename_outline_rounded,
                      color: semantic.coral,
                      backgroundColor: semantic.coral.withValues(alpha: 0.12),
                      size: 48,
                      iconSize: 24,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Writing Practice',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Write emails, messages & answers with instant feedback and examples.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: semantic.coral,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            // 6 AI Conversation Scenarios
            SectionHeader(
              title: 'AI Conversation Practice',
              subtitle: 'Real-life voice & chat roleplay scenarios',
              accentColor: semantic.caramel,
              trailing: widget.onOpenHistory != null
                  ? TextButton.icon(
                      onPressed: widget.onOpenHistory,
                      icon: const Icon(Icons.history_rounded, size: 16),
                      label: const Text('History'),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.15,
              ),
              itemCount: aiScenarios.length,
              itemBuilder: (context, index) {
                final scenario = aiScenarios[index];
                final accent = semantic.accentForCategory(scenario.categoryKey);
                final bg = semantic.containerForCategory(scenario.categoryKey);
                return PremiumSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 18,
                  onTap: () => _openScenario(scenario),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AccentIconBadge(
                        icon: _iconForScenario(scenario.categoryKey),
                        color: accent,
                        backgroundColor: bg,
                        size: 38,
                        iconSize: 19,
                        borderRadius: 11,
                      ),
                      const Spacer(),
                      Text(
                        scenario.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        scenario.difficulty,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Existing Multiple-choice Call Simulator Scenarios
            SectionHeader(
              title: 'Choose a Scenario',
              subtitle: '${scenarios.length} guided call simulator drills',
              accentColor: semantic.teal,
            ),
            const SizedBox(height: 12),
            for (final topic in scenarios) ...[
              _ScenarioCard(
                topic: topic,
                isCompleted: progress.isTopicCompleted(topic.id),
                onTap: () => _openSimulator(topic),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 14),
            SectionHeader(
              title: 'Recent Practice',
              subtitle: 'Your latest simulated call evaluations',
              accentColor: semantic.milkChocolate,
            ),
            const SizedBox(height: 12),
            if (recent.isEmpty)
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: Icons.history_toggle_off_rounded,
                      color: semantic.caramel,
                      backgroundColor: semantic.violetContainer,
                      size: 42,
                      iconSize: 20,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'No practice attempts yet. Finish a call to save your first score here.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: semantic.textMuted,
                          height: 1.44,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final record in recent) ...[
                Builder(
                  builder: (context) {
                    final scoreAccent = semantic.accentForScore(record.score);
                    final topic = findTopicById(record.topicId);
                    return PremiumSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      onTap: topic != null && topic.hasPractice
                          ? () => _openSimulator(topic)
                          : null,
                      child: Row(
                        children: [
                          AnimatedProgressRing(
                            value: record.score,
                            size: 48,
                            strokeWidth: 4.5,
                            activeColor: scoreAccent,
                            trackColor: semantic.cardBorder,
                            center: Text(
                              '${(record.score * 100).round()}%',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: scoreAccent,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.topicTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${record.correctCount}/${record.totalCount} correct · ${_formatDate(record.completedAtIso)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: semantic.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (topic != null && topic.hasPractice) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.replay_rounded,
                              size: 18,
                              color: scoreAccent,
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
          ],
        );
      },
    );
  }

  static String _formatDate(String iso) {
    final date = DateTime.tryParse(iso)?.toLocal();
    if (date == null) return iso;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day}/${date.month}/${date.year} $hour:$minute';
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.topic,
    required this.isCompleted,
    required this.onTap,
  });

  final ConversationTopic topic;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final category = categoryForTopic(topic);
    final categoryKey = category?.categoryKey ?? '';
    final accent = semantic.accentForCategory(categoryKey);
    final container = semantic.containerForCategory(categoryKey);
    final diffAccent = semantic.accentForDifficulty(topic.difficulty);
    final diffContainer = semantic.containerForDifficulty(topic.difficulty);

    return PremiumSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      accentColor: isCompleted ? semantic.teal : accent,
      onTap: onTap,
      child: Row(
        children: [
          AccentIconBadge(
            icon: iconForCategory(categoryKey),
            color: accent,
            backgroundColor: container,
            size: 46,
            iconSize: 21,
            borderRadius: 14,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  categoryTitleFor(topic.categoryId),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    MetaPill(
                      label: topic.difficulty,
                      backgroundColor: diffContainer,
                      foregroundColor: diffAccent,
                      borderColor: diffAccent.withValues(alpha: 0.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                    ),
                    MetaPill(
                      label: '${topic.practicePrompts.length} prompts',
                      foregroundColor: semantic.textMuted,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                    ),
                    if (isCompleted)
                      MetaPill(
                        icon: Icons.check_circle_rounded,
                        label: 'Completed',
                        backgroundColor: semantic.successContainer,
                        foregroundColor: semantic.teal,
                        borderColor: semantic.teal.withValues(alpha: 0.22),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: 0.24)),
            ),
            child: Icon(Icons.play_arrow_rounded, color: accent, size: 22),
          ),
        ],
      ),
    );
  }
}
