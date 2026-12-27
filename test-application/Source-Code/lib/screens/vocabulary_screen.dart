import 'package:material_ui/material_ui.dart';

import '../data/learning_data.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import 'speaking_practice_screen.dart';

enum VocabularyTab { words, sentences }

/// Daily English Words & Common English Sentences studio with TTS playback
/// and direct Speaking Practice launch.
class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({
    super.key,
    required this.repository,
    required this.ttsController,
    this.initialTab = VocabularyTab.words,
    this.embedded = false,
  });

  final ProgressRepository repository;
  final TtsController ttsController;
  final VocabularyTab initialTab;
  final bool embedded;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  late VocabularyTab _tab;
  String _sentenceCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  void _openSpeakingForWord(int index) {
    final targets = dailyVocabularyWords
        .map(
          (w) => SpeakingTarget(
            id: w.id,
            text: w.example,
            contextLabel: 'Vocabulary · ${w.word}',
            meaning: '${w.word} (${w.partOfSpeech}): ${w.meaning}',
          ),
        )
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpeakingPracticeScreen(
          repository: widget.repository,
          ttsController: widget.ttsController,
          targets: targets,
          initialIndex: index,
        ),
      ),
    );
  }

  void _openSpeakingForSentence(List<CommonSentence> list, int index) {
    final targets = list
        .map(
          (s) => SpeakingTarget(
            id: s.id,
            text: s.sentence,
            contextLabel: s.category,
            meaning: s.context,
          ),
        )
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpeakingPracticeScreen(
          repository: widget.repository,
          ttsController: widget.ttsController,
          targets: targets,
          initialIndex: index,
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final filteredSentences = _sentenceCategory == 'All'
        ? commonEnglishSentences
        : commonEnglishSentences
            .where((s) => s.category == _sentenceCategory)
            .toList();

    return ListenableBuilder(
      listenable: Listenable.merge([widget.repository, widget.ttsController]),
      builder: (context, _) {
        final progress = widget.repository.state;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            SegmentedButton<VocabularyTab>(
              segments: const [
                ButtonSegment(
                  value: VocabularyTab.words,
                  icon: Icon(Icons.auto_stories_outlined, size: 17),
                  label: Text('Daily Words'),
                ),
                ButtonSegment(
                  value: VocabularyTab.sentences,
                  icon: Icon(Icons.format_quote_rounded, size: 17),
                  label: Text('Common Sentences'),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (selection) {
                setState(() => _tab = selection.first);
              },
            ),
            const SizedBox(height: 16),
            if (_tab == VocabularyTab.words) ...[
              SectionHeader(
                title: 'Daily English Words',
                subtitle:
                    '${progress.learnedWordsCount}/${dailyVocabularyWords.length} learned · Tap listen or practice speaking',
                accentColor: semantic.milkChocolate,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < dailyVocabularyWords.length; i++) ...[
                Builder(
                  builder: (context) {
                    final word = dailyVocabularyWords[i];
                    final learned = progress.isWordLearned(word.id);
                    final saved = progress.isWordBookmarked(word.id);
                    final active =
                        widget.ttsController.isActive('word_${word.id}') &&
                            widget.ttsController.isSpeaking;
                    return PremiumSurfaceCard(
                      accentColor: learned
                          ? semantic.teal
                          : saved
                              ? semantic.coral
                              : semantic.caramel,
                      padding: const EdgeInsets.fromLTRB(18, 15, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      word.word,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${word.phonetic} · ${word.partOfSpeech}',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: semantic.caramel,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              MetaPill(
                                label: word.category,
                                backgroundColor: semantic.infoContainer,
                                foregroundColor: semantic.milkChocolate,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            word.meaning,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: semantic.subtleSurface,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              '"${word.example}"',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  if (active) {
                                    widget.ttsController.stop();
                                  } else {
                                    widget.ttsController.speak(
                                      '${word.word}. ${word.example}',
                                      id: 'word_${word.id}',
                                      rate: progress.speechRate,
                                    );
                                  }
                                },
                                icon: Icon(
                                  active
                                      ? Icons.stop_rounded
                                      : Icons.volume_up_outlined,
                                  size: 17,
                                ),
                                label: Text(active ? 'Stop' : 'Listen'),
                              ),
                              TextButton.icon(
                                onPressed: () => _openSpeakingForWord(i),
                                icon: const Icon(Icons.mic_none_rounded,
                                    size: 17),
                                label: const Text('Speak'),
                              ),
                              TextButton.icon(
                                onPressed: () => widget.repository
                                    .toggleWordLearned(word.id),
                                icon: Icon(
                                  learned
                                      ? Icons.check_circle_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 17,
                                  color: learned ? semantic.teal : null,
                                ),
                                label: Text(learned ? 'Learned' : 'Learn'),
                              ),
                              IconButton(
                                tooltip: saved
                                    ? 'Remove bookmark'
                                    : 'Bookmark word',
                                onPressed: () => widget.repository
                                    .toggleWordBookmarked(word.id),
                                icon: Icon(
                                  saved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: saved
                                      ? semantic.coral
                                      : semantic.textMuted,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ] else ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in commonSentenceCategories) ...[
                      ChoiceChip(
                        label: Text(category),
                        selected: _sentenceCategory == category,
                        onSelected: (_) {
                          setState(() => _sentenceCategory = category);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SectionHeader(
                title: 'Common English Sentences',
                subtitle:
                    '${filteredSentences.length} practical expressions for everyday calls & chats',
                accentColor: semantic.caramel,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < filteredSentences.length; i++) ...[
                Builder(
                  builder: (context) {
                    final item = filteredSentences[i];
                    final active =
                        widget.ttsController.isActive('sent_${item.id}') &&
                            widget.ttsController.isSpeaking;
                    return PremiumSurfaceCard(
                      accentColor: semantic.milkChocolate,
                      padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              MetaPill(
                                label: item.category,
                                backgroundColor: semantic.infoContainer,
                                foregroundColor: semantic.milkChocolate,
                              ),
                              const SizedBox(width: 6),
                              MetaPill(
                                label: item.tone,
                                foregroundColor: semantic.textMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '"${item.sentence}"',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.context,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  if (active) {
                                    widget.ttsController.stop();
                                  } else {
                                    widget.ttsController.speak(
                                      item.sentence,
                                      id: 'sent_${item.id}',
                                      rate: progress.speechRate,
                                    );
                                  }
                                },
                                icon: Icon(
                                  active
                                      ? Icons.stop_rounded
                                      : Icons.volume_up_outlined,
                                  size: 17,
                                ),
                                label: Text(active ? 'Stop' : 'Listen'),
                              ),
                              const SizedBox(width: 6),
                              TextButton.icon(
                                onPressed: () => _openSpeakingForSentence(
                                  filteredSentences,
                                  i,
                                ),
                                icon: const Icon(Icons.mic_none_rounded,
                                    size: 17),
                                label: const Text('Practice'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 11),
              ],
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) return _buildContent(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Vocabulary & Sentences')),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: context.semanticColors.pageBackgroundGradient,
        ),
        child: _buildContent(context),
      ),
    );
  }
}
