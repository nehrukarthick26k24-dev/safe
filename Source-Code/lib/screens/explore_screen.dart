import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../theme/app_theme.dart';
import '../widgets/place_category_icon.dart';
import '../widgets/saved_place_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.places,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onAddPlace,
    required this.onEditPlace,
  });

  final List<SafePlace> places;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;
  final VoidCallback onAddPlace;
  final ValueChanged<SafePlace> onEditPlace;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';

  List<SafePlace> get _results {
    final query = _query.trim().toLowerCase();
    return widget.places.where((place) {
      final matchesCategory =
          widget.selectedCategory == null || place.category == widget.selectedCategory;
      final matchesQuery = query.isEmpty ||
          place.name.toLowerCase().contains(query) ||
          place.address.toLowerCase().contains(query) ||
          place.notes.toLowerCase().contains(query) ||
          place.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Explore place categories',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Categories organize places you enter. SafeMate does not fetch live nearby locations.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('explore-place-search'),
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search saved places',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: SafePlace.categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 98,
            ),
            itemBuilder: (context, index) {
              final category = SafePlace.categories[index];
              final count = widget.places.where((place) => place.category == category).length;
              final selected = widget.selectedCategory == category;
              return _CategoryCard(
                category: category,
                count: count,
                selected: selected,
                onTap: () => widget.onCategorySelected(selected ? null : category),
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.selectedCategory ?? 'All saved places',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              if (widget.selectedCategory != null)
                TextButton(
                  onPressed: () => widget.onCategorySelected(null),
                  child: const Text('Clear'),
                ),
            ],
          ),
          if (_results.isEmpty)
            _NoCategoryResults(
              category: widget.selectedCategory,
              query: _query,
              onAddPlace: widget.onAddPlace,
            )
          else
            for (final place in _results)
              SavedPlaceCard(
                place: place,
                onTap: () => widget.onEditPlace(place),
              ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String category;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: selected ? colors.primaryContainer : colors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.softPink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(placeCategoryIcon(category), color: AppTheme.navy, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$count saved',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoCategoryResults extends StatelessWidget {
  const _NoCategoryResults({
    required this.category,
    required this.query,
    required this.onAddPlace,
  });

  final String? category;
  final String query;
  final VoidCallback onAddPlace;

  @override
  Widget build(BuildContext context) {
    final hasFilter = category != null || query.trim().isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.explore_outlined, color: AppTheme.purple, size: 30),
            const SizedBox(height: 8),
            Text(hasFilter ? 'No matching places yet' : 'Your saved places will appear here'),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onAddPlace,
              icon: const Icon(Icons.add),
              label: const Text('Add place'),
            ),
          ],
        ),
      ),
    );
  }
}
