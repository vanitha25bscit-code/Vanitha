import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../data/flashcard_data.dart';
import '../data/learning_data.dart';
import '../models/progress_models.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

enum FlashcardDeck { vocabulary, phrases, saved }

/// Offline flashcard review deck for daily words, telephone phrases, and
/// bookmarked items that need another look.
class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.repository,
    required this.ttsController,
    this.initialDeck = FlashcardDeck.vocabulary,
  });

  final ProgressRepository repository;
  final TtsController ttsController;
  final FlashcardDeck initialDeck;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late FlashcardDeck _deck;
  int _index = 0;
  bool _revealed = false;
  bool _finished = false;
  bool _answering = false;
  int _knownCount = 0;
  int _reviewCount = 0;

  @override
  void initState() {
    super.initState();
    _deck = widget.initialDeck;
  }

  List<Flashcard> _cardsFor(UserProgress progress) {
    return switch (_deck) {
      FlashcardDeck.vocabulary => vocabularyFlashcards,
      FlashcardDeck.phrases => phraseFlashcards,
      FlashcardDeck.saved => savedFlashcards(
          wordIds: progress.bookmarkedWordIds,
          phraseIds: progress.bookmarkedPhraseIds,
        ),
    };
  }

  void _selectDeck(FlashcardDeck deck) {
    if (_deck == deck) return;
    setState(() {
      _deck = deck;
      _resetSessionState();
    });
  }

  void _resetSession() {
    setState(_resetSessionState);
  }

  void _resetSessionState() {
    _index = 0;
    _revealed = false;
    _finished = false;
    _knownCount = 0;
    _reviewCount = 0;
  }

  Future<void> _answer({required bool known}) async {
    if (_answering) return;
    final progress = widget.repository.state;
    final cards = _cardsFor(progress);
    if (_index >= cards.length) return;
    final card = cards[_index];
    _answering = true;
    try {
      if (known) {
        if (card.kind == FlashcardKind.vocabulary &&
            !progress.isWordLearned(card.sourceId)) {
          await widget.repository.toggleWordLearned(card.sourceId);
        } else if (card.kind == FlashcardKind.phrase &&
            !progress.isPhraseLearned(card.sourceId)) {
          await widget.repository.togglePhraseLearned(card.sourceId);
        } else {
          await widget.repository.recordStudyActivity();
        }
      } else {
        if (card.kind == FlashcardKind.vocabulary &&
            !progress.isWordBookmarked(card.sourceId)) {
          await widget.repository.toggleWordBookmarked(card.sourceId);
        } else if (card.kind == FlashcardKind.phrase &&
            !progress.isPhraseBookmarked(card.sourceId)) {
          await widget.repository.togglePhraseBookmarked(card.sourceId);
        } else {
          await widget.repository.recordStudyActivity();
        }
      }
    } finally {
      _answering = false;
    }
    if (!mounted) return;
    setState(() {
      if (known) {
        _knownCount++;
      } else {
        _reviewCount++;
      }
      if (_index >= cards.length - 1) {
        _finished = true;
        _revealed = false;
      } else {
        _index++;
        _revealed = false;
      }
    });
  }

  void _speak(Flashcard card) {
    final id = 'flashcard_${card.id}';
    if (widget.ttsController.isActive(id)) {
      widget.ttsController.stop();
      return;
    }
    widget.ttsController.speak(
      card.speechText,
      id: id,
      rate: widget.repository.state.speechRate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Flashcards'),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.repository,
          widget.ttsController,
        ]),
        builder: (context, _) {
          final theme = Theme.of(context);
          final semantic = context.semanticColors;
          final progress = widget.repository.state;
          final cards = _cardsFor(progress);
          final savedCount = progress.bookmarkedWordIds.length +
              progress.bookmarkedPhraseIds.length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Text(
                'Tap a card to reveal the answer, then rate yourself. Known cards are marked learned and cards you need to review are bookmarked for later.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: semantic.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DeckChip(
                    key: const ValueKey('flashcard_deck_vocabulary'),
                    label: 'Vocabulary (${dailyVocabularyWords.length})',
                    icon: Icons.auto_stories_outlined,
                    selected: _deck == FlashcardDeck.vocabulary,
                    accent: semantic.teal,
                    selectedBackground: semantic.successContainer,
                    onSelected: () => _selectDeck(FlashcardDeck.vocabulary),
                  ),
                  _DeckChip(
                    key: const ValueKey('flashcard_deck_phrases'),
                    label: 'Phone Phrases (${allCurriculumPhrases.length})',
                    icon: Icons.forum_outlined,
                    selected: _deck == FlashcardDeck.phrases,
                    accent: semantic.caramel,
                    selectedBackground: semantic.violetContainer,
                    onSelected: () => _selectDeck(FlashcardDeck.phrases),
                  ),
                  _DeckChip(
                    key: const ValueKey('flashcard_deck_saved'),
                    label: 'Saved ($savedCount)',
                    icon: Icons.bookmark_outline_rounded,
                    selected: _deck == FlashcardDeck.saved,
                    accent: semantic.coral,
                    selectedBackground: semantic.coralContainer,
                    onSelected: () => _selectDeck(FlashcardDeck.saved),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (cards.isEmpty)
                _EmptyDeck(deck: _deck)
              else if (_finished)
                _buildSummary(context, cards.length)
              else
                _buildStudyCard(context, cards),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStudyCard(BuildContext context, List<Flashcard> cards) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final card = cards[_index];
    final isVocabulary = card.kind == FlashcardKind.vocabulary;
    final accent = isVocabulary ? semantic.teal : semantic.caramel;
    final container = isVocabulary
        ? semantic.successContainer
        : semantic.violetContainer;
    final isSpeaking = widget.ttsController.isActive('flashcard_${card.id}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Card ${_index + 1} of ${cards.length}',
              key: const ValueKey('flashcard_counter'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: semantic.textMuted,
              ),
            ),
            MetaPill(
              label: 'Known $_knownCount · Review $_reviewCount',
              backgroundColor: semantic.subtleSurface,
              foregroundColor: semantic.textMuted,
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedGradientBar(
          value: (_index + 1) / cards.length,
          height: 6,
          colors: [accent],
        ),
        const SizedBox(height: 16),
        PremiumSurfaceCard(
          key: const ValueKey('flashcard_tile'),
          accentColor: accent,
          padding: const EdgeInsets.all(20),
          onTap: () => setState(() => _revealed = !_revealed),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 240),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    MetaPill(
                      icon: isVocabulary
                          ? Icons.auto_stories_outlined
                          : Icons.forum_outlined,
                      label: isVocabulary ? 'VOCABULARY' : 'TELEPHONE PHRASE',
                      backgroundColor: container,
                      foregroundColor: accent,
                    ),
                    const Spacer(),
                    IconButton(
                      key: const ValueKey('flashcard_listen_button'),
                      tooltip: 'Listen to card',
                      onPressed: () => _speak(card),
                      icon: Icon(
                        isSpeaking
                            ? Icons.stop_circle_outlined
                            : Icons.volume_up_rounded,
                        color: accent,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 14,
                  ),
                  child: _revealed
                      ? Column(
                          children: [
                            Text(
                              card.front,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.32,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              card.hint,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.textMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: semantic.subtleSurface,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: semantic.cardBorder),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'MEANING',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    card.back,
                                    key: const ValueKey('flashcard_back_text'),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '"${card.example}"',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.textMuted,
                                fontStyle: FontStyle.italic,
                                height: 1.4,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Text(
                              card.front,
                              key: const ValueKey('flashcard_front_text'),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.26,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              card.hint,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.textMuted,
                              ),
                            ),
                            const SizedBox(height: 18),
                            MetaPill(
                              icon: Icons.touch_app_outlined,
                              label: 'Tap card to reveal answer',
                              backgroundColor: container,
                              foregroundColor: accent,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!_revealed)
          FilledButton.icon(
            key: const ValueKey('flashcard_show_button'),
            onPressed: () => setState(() => _revealed = true),
            icon: const Icon(Icons.flip_rounded, size: 18),
            label: const Text('Show Answer'),
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('flashcard_review_button'),
                  onPressed: _answering
                      ? null
                      : () => _answer(known: false),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Need Review'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('flashcard_known_button'),
                  onPressed: _answering ? null : () => _answer(known: true),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Got It'),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context, int total) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final ratio = total == 0 ? 0.0 : _knownCount / total;
    final percent = (ratio * 100).round();

    return PremiumSurfaceCard(
      key: const ValueKey('flashcard_summary'),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          AnimatedProgressRing(
            value: ratio,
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
            'Deck complete!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'You knew $_knownCount of $total cards. $_reviewCount card${_reviewCount == 1 ? '' : 's'} saved for review.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: semantic.textMuted,
              height: 1.45,
            ),
          ),
          if (_reviewCount > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Need Review cards were added to your Saved deck and bookmarks.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: semantic.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('flashcard_restart_button'),
              onPressed: _resetSession,
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: const Text('Restart Deck'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckChip extends StatelessWidget {
  const _DeckChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.selectedBackground,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final Color selectedBackground;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      backgroundColor: theme.colorScheme.surface,
      selectedColor: selectedBackground,
      side: BorderSide(
        color: selected
            ? accent.withValues(alpha: 0.45)
            : semantic.cardBorder,
      ),
      avatar: Icon(
        icon,
        size: 16,
        color: selected ? accent : semantic.textMuted,
      ),
      onSelected: (_) => onSelected(),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected ? accent : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _EmptyDeck extends StatelessWidget {
  const _EmptyDeck({required this.deck});

  final FlashcardDeck deck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return PremiumSurfaceCard(
      key: const ValueKey('flashcards_empty_state'),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          AccentIconBadge(
            icon: Icons.bookmark_border_rounded,
            color: semantic.coral,
            backgroundColor: semantic.coralContainer,
            size: 52,
            iconSize: 26,
          ),
          const SizedBox(height: 14),
          Text(
            'No saved flashcards yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            deck == FlashcardDeck.saved
                ? 'Bookmark words from Vocabulary or phrases from Topics, or choose Need Review while studying a deck.'
                : 'No cards are available in this deck right now.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: semantic.textMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
