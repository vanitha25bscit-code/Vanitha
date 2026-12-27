import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

@immutable
class ShoppingDialogueLine {
  const ShoppingDialogueLine({
    required this.speaker,
    required this.text,
    required this.isCustomer,
  });

  final String speaker;
  final String text;
  final bool isCustomer;
}

@immutable
class ShoppingConversationLesson {
  const ShoppingConversationLesson({
    required this.id,
    required this.title,
    required this.category,
    required this.tip,
    required this.lines,
  });

  final String id;
  final String title;
  final String category;
  final String tip;
  final List<ShoppingDialogueLine> lines;
}

/// Clean shopping conversations screen teaching polite, everyday retail English
/// with natural dialogues and audio playback.
class ShoppingConversationsScreen extends StatefulWidget {
  const ShoppingConversationsScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<ShoppingConversationsScreen> createState() =>
      _ShoppingConversationsScreenState();
}

class _ShoppingConversationsScreenState
    extends State<ShoppingConversationsScreen> {
  String _selectedCategory = 'All';

  static const _lessons = <ShoppingConversationLesson>[
    ShoppingConversationLesson(
      id: 'shop_clothes',
      title: 'Buying a Shirt',
      category: 'Clothing',
      tip: 'Use "Do you have this in..." to ask politely for another size or color.',
      lines: [
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Hello! Can I help you find anything today?',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Yes, please. I am looking for a blue cotton shirt in medium.',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Here is one in medium. Would you like to try it on?',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Sure, where are the fitting rooms?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Right at the back on your left.',
          isCustomer: false,
        ),
      ],
    ),
    ShoppingConversationLesson(
      id: 'shop_grocery',
      title: 'At the Grocery Store',
      category: 'Groceries',
      tip: 'Use "Could you tell me where..." when looking for an aisle or item.',
      lines: [
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Excuse me, could you tell me where the olive oil is?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'It is in aisle four, right next to the spices.',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Thank you. Are these apples fresh today?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Yes, they arrived this morning.',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Great, I will take one kilogram, please.',
          isCustomer: true,
        ),
      ],
    ),
    ShoppingConversationLesson(
      id: 'shop_price',
      title: 'Asking About Price & Discounts',
      category: 'Checkout',
      tip: 'Always confirm the final price and payment method before paying.',
      lines: [
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'How much is this backpack?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'It is twelve hundred rupees, and there is a ten percent student discount.',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'That is a good deal. Can I pay by UPI or card?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Yes, both are accepted at the counter.',
          isCustomer: false,
        ),
      ],
    ),
    ShoppingConversationLesson(
      id: 'shop_electronics',
      title: 'Buying Headphones',
      category: 'Electronics',
      tip: 'Ask about warranty and return time for electronic items.',
      lines: [
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Hi, do these wireless headphones have a good battery life?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Yes, they last up to twenty hours on a single charge.',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Do they come with a warranty?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Yes, there is a one-year manufacturer warranty with your bill.',
          isCustomer: false,
        ),
      ],
    ),
    ShoppingConversationLesson(
      id: 'shop_return',
      title: 'Exchanging or Returning an Item',
      category: 'Returns',
      tip: 'Keep your receipt handy and state the reason calmly.',
      lines: [
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Hello, I bought these shoes yesterday, but they are a bit tight. May I exchange them?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Of course! Do you have the receipt with you?',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Yes, here it is. Could I try size nine instead?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Certainly, I will bring a size nine right away.',
          isCustomer: false,
        ),
      ],
    ),
    ShoppingConversationLesson(
      id: 'shop_pharmacy',
      title: 'At the Pharmacy',
      category: 'Essentials',
      tip: 'State clearly what you need and ask how often to use it.',
      lines: [
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'Excuse me, do you have something for a mild sore throat?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'Yes, these throat lozenges are very helpful.',
          isCustomer: false,
        ),
        ShoppingDialogueLine(
          speaker: 'Customer',
          text: 'How many should I take in a day?',
          isCustomer: true,
        ),
        ShoppingDialogueLine(
          speaker: 'Staff',
          text: 'One every four hours, as written on the pack.',
          isCustomer: false,
        ),
      ],
    ),
  ];

  List<String> get _categories {
    final set = <String>{'All'};
    for (final lesson in _lessons) {
      set.add(lesson.category);
    }
    return set.toList();
  }

  List<ShoppingConversationLesson> get _visibleLessons {
    if (_selectedCategory == 'All') return _lessons;
    return _lessons.where((l) => l.category == _selectedCategory).toList();
  }

  void _speakLine(String id, String text) {
    widget.ttsController.speak(
      text,
      id: id,
      rate: widget.repository.state.speechRate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final lessons = _visibleLessons;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Shopping Conversations'),
      ),
      body: ListenableBuilder(
        listenable: widget.ttsController,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            children: [
              Text(
                'Practice polite, natural English for stores, groceries, checkout, and returns.',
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
              for (final lesson in lessons) ...[
                PremiumSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lesson.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          MetaPill(
                            label: lesson.category,
                            backgroundColor: semantic.coralContainer,
                            foregroundColor: semantic.coral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tip: ${lesson.tip}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < lesson.lines.length; i++) ...[
                        _ShoppingLineTile(
                          id: '${lesson.id}_$i',
                          line: lesson.lines[i],
                          isSpeaking: widget.ttsController.activeId ==
                              '${lesson.id}_$i',
                          onSpeak: () =>
                              _speakLine('${lesson.id}_$i', lesson.lines[i].text),
                        ),
                        if (i != lesson.lines.length - 1)
                          const SizedBox(height: 8),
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

class _ShoppingLineTile extends StatelessWidget {
  const _ShoppingLineTile({
    required this.id,
    required this.line,
    required this.isSpeaking,
    required this.onSpeak,
  });

  final String id;
  final ShoppingDialogueLine line;
  final bool isSpeaking;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    final bg = line.isCustomer ? semantic.learnerBubble : semantic.callerBubble;
    final border = isSpeaking
        ? semantic.teal
        : (line.isCustomer
            ? semantic.learnerBubbleBorder
            : semantic.callerBubbleBorder);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.speaker.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: line.isCustomer ? semantic.teal : semantic.caramel,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  line.text,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('shop_speak_$id'),
            tooltip: 'Listen to line',
            onPressed: onSpeak,
            icon: Icon(
              isSpeaking ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
              size: 19,
              color: isSpeaking ? semantic.teal : semantic.milkChocolate,
            ),
          ),
        ],
      ),
    );
  }
}
