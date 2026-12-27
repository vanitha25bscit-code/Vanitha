import 'package:material_ui/material_ui.dart';

import '../data/learning_data.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// Clean, beginner-friendly screen showing everyday English conversations as
/// simple Question & Answer pairs with optional audio playback.
class BeginnerQaScreen extends StatefulWidget {
  const BeginnerQaScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<BeginnerQaScreen> createState() => _BeginnerQaScreenState();
}

class _BeginnerQaScreenState extends State<BeginnerQaScreen> {
  String _selectedCategory = 'All';

  List<String> get _categories {
    final unique = <String>{'All'};
    for (final topic in beginnerDailyConversations) {
      unique.add(topic.category);
    }
    return unique.toList();
  }

  List<BeginnerConversationTopic> get _visibleTopics {
    if (_selectedCategory == 'All') return beginnerDailyConversations;
    return beginnerDailyConversations
        .where((topic) => topic.category == _selectedCategory)
        .toList();
  }

  void _speakPair(String id, BeginnerQAPair pair) {
    widget.ttsController.speak(
      'Question: ${pair.question} Answer: ${pair.answer}',
      id: id,
      rate: widget.repository.state.speechRate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final topics = _visibleTopics;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Daily Beginner Q&A'),
      ),
      body: ListenableBuilder(
        listenable: widget.ttsController,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Text(
                'Simple everyday questions and answers you can read, listen to, and practice out loud.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: semantic.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in _categories) ...[
                      ChoiceChip(
                        selected: _selectedCategory == category,
                        label: Text(category),
                        onSelected: (_) {
                          setState(() => _selectedCategory = category);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final topic in topics) ...[
                PremiumSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              topic.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          MetaPill(
                            label: topic.category,
                            backgroundColor: semantic.infoContainer,
                            foregroundColor: colorScheme.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topic.tip,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (var i = 0; i < topic.pairs.length; i++) ...[
                        _QaPairTile(
                          id: '${topic.id}_$i',
                          pair: topic.pairs[i],
                          isSpeaking:
                              widget.ttsController.activeId == '${topic.id}_$i',
                          onSpeak: () =>
                              _speakPair('${topic.id}_$i', topic.pairs[i]),
                        ),
                        if (i != topic.pairs.length - 1)
                          const SizedBox(height: 10),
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

class _QaPairTile extends StatelessWidget {
  const _QaPairTile({
    required this.id,
    required this.pair,
    required this.isSpeaking,
    required this.onSpeak,
  });

  final String id;
  final BeginnerQAPair pair;
  final bool isSpeaking;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: semantic.subtleSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSpeaking ? semantic.teal : semantic.cardBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Q: ${pair.question}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A: ${pair.answer}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: semantic.teal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('qa_speak_$id'),
            tooltip: 'Listen to question and answer',
            onPressed: onSpeak,
            icon: Icon(
              isSpeaking ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
              size: 20,
              color: isSpeaking ? semantic.teal : semantic.milkChocolate,
            ),
          ),
        ],
      ),
    );
  }
}
