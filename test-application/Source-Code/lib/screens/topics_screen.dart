import 'package:material_ui/material_ui.dart';

import '../data/curriculum_data.dart';
import '../models/topic_models.dart';
import '../services/progress_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import '../widgets/topic_card.dart';

/// Topics browser with keyword search, category filters, and completion badges.
class TopicsScreen extends StatefulWidget {
  const TopicsScreen({
    super.key,
    required this.repository,
    required this.onOpenTopic,
    this.onOpenVocabulary,
  });

  final ProgressRepository repository;
  final ValueChanged<ConversationTopic> onOpenTopic;
  final VoidCallback? onOpenVocabulary;

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategoryId = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ConversationTopic> get _visibleTopics {
    final query = _searchController.text.trim().toLowerCase();
    return curriculumTopics.where((topic) {
      if (_selectedCategoryId.isNotEmpty &&
          topic.categoryId != _selectedCategoryId) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchable = <String>[
        topic.title,
        topic.overview,
        topic.difficulty,
        categoryTitleFor(topic.categoryId),
        ...topic.keyPhrases.map((phrase) => phrase.phrase),
      ];
      return searchable.any((value) => value.toLowerCase().contains(query));
    }).toList(growable: false);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  void _clearFilters() {
    _searchController.clear();
    _selectedCategoryId = '';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final visibleTopics = _visibleTopics;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        FadeSlideEntrance(
          child: GradientHeroBanner(
            gradient: semantic.topicsGradient,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const HeroBadgePill(
                      icon: Icons.menu_book_rounded,
                      label: 'TELEPHONE SCENARIOS',
                    ),
                    const Spacer(),
                    AcousticWaveGraphic(
                      color: Colors.white,
                      width: 44,
                      height: 20,
                      opacity: 0.7,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Telephone Conversation Topics',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.45,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Filter by category or search a phrase, then open a module for etiquette tips and an example call.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    HeroBadgePill(
                      icon: Icons.layers_outlined,
                      label: '${curriculumTopics.length} modules',
                    ),
                    HeroBadgePill(
                      icon: Icons.category_outlined,
                      label: '${topicCategories.length} categories',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (widget.onOpenVocabulary != null) ...[
          const SizedBox(height: 14),
          PremiumSurfaceCard(
            accentColor: semantic.teal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            onTap: widget.onOpenVocabulary,
            child: Row(
              children: [
                AccentIconBadge(
                  icon: Icons.auto_stories_outlined,
                  color: semantic.teal,
                  backgroundColor: semantic.successContainer,
                  size: 40,
                  iconSize: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Words & Common Sentences',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        'Listen via audio & practice speaking',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: semantic.teal),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search topics, phrases, or difficulty',
            prefixIcon: Icon(
              Icons.search_rounded,
              color: semantic.royalBlue,
            ),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, size: 19),
                    onPressed: _clearSearch,
                  ),
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _CategoryFilterChip(
                selected: _selectedCategoryId.isEmpty,
                label: 'All topics',
                icon: Icons.grid_view_rounded,
                accent: theme.colorScheme.primary,
                container: theme.colorScheme.primaryContainer,
                onSelected: (_) => setState(() => _selectedCategoryId = ''),
              ),
              const SizedBox(width: 8),
              for (final category in topicCategories) ...[
                _CategoryFilterChip(
                  selected: _selectedCategoryId == category.id,
                  label: category.title,
                  icon: iconForCategory(category.categoryKey),
                  accent: semantic.accentForCategory(category.categoryKey),
                  container:
                      semantic.containerForCategory(category.categoryKey),
                  onSelected: (selected) {
                    setState(
                      () => _selectedCategoryId = selected ? category.id : '',
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${visibleTopics.length} ${visibleTopics.length == 1 ? 'module' : 'modules'}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: semantic.textMuted,
              ),
            ),
            if (_selectedCategoryId.isNotEmpty ||
                _searchController.text.isNotEmpty)
              TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                label: const Text('Clear filters'),
                style: TextButton.styleFrom(
                  foregroundColor: semantic.coral,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        visibleTopics.isEmpty
              ? PremiumSurfaceCard(
                  key: const ValueKey('empty_topics'),
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      AccentIconBadge(
                        icon: Icons.search_off_rounded,
                        color: semantic.violet,
                        backgroundColor: semantic.violetContainer,
                        size: 54,
                        iconSize: 26,
                        borderRadius: 16,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No topics match those filters.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try a broader keyword or reset your category filter.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: const Text('Show all topics'),
                      ),
                    ],
                  ),
                )
              : ListenableBuilder(
                  key: ValueKey(
                    'topics_${_selectedCategoryId}_${_searchController.text}',
                  ),
                  listenable: widget.repository,
                  builder: (context, _) {
                    return Column(
                      children: [
                        for (final topic in visibleTopics) ...[
                          TopicCard(
                            topic: topic,
                            category: categoryForTopic(topic),
                            isCompleted: widget.repository.state
                                .isTopicCompleted(topic.id),
                            onTap: () => widget.onOpenTopic(topic),
                          ),
                          const SizedBox(height: 13),
                        ],
                      ],
                    );
                  },
                ),
      ],
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.selected,
    required this.label,
    required this.icon,
    required this.accent,
    required this.container,
    required this.onSelected,
  });

  final bool selected;
  final String label;
  final IconData icon;
  final Color accent;
  final Color container;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      onSelected: onSelected,
      backgroundColor: theme.colorScheme.surface,
      selectedColor: container,
      side: BorderSide(
        color: selected ? accent.withValues(alpha: 0.45) : semantic.cardBorder,
        width: selected ? 1.2 : 1.0,
      ),
      avatar: Icon(
        icon,
        size: 16,
        color: selected ? accent : semantic.textMuted,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected ? accent : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
