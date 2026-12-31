import 'package:material_ui/material_ui.dart';

import '../models/geo_coordinates.dart';
import '../models/safe_place.dart';
import '../theme/app_theme.dart';
import '../services/place_distance_service.dart';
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
    required this.onNavigatePlace,
    required this.onToggleBookmark,
    required this.currentLocation,
    required this.isLocating,
    required this.onEnableDistanceSort,
    required this.onDisableDistanceSort,
  });

  final List<SafePlace> places;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;
  final VoidCallback onAddPlace;
  final ValueChanged<SafePlace> onEditPlace;
  final ValueChanged<SafePlace> onNavigatePlace;
  final ValueChanged<SafePlace> onToggleBookmark;
  final GeoCoordinates? currentLocation;
  final bool isLocating;
  final VoidCallback onEnableDistanceSort;
  final VoidCallback onDisableDistanceSort;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _distanceService = const PlaceDistanceService();
  String _query = '';

  List<SafePlace> get _results {
    final query = _query.trim().toLowerCase();
    final results = widget.places.where((place) {
      final matchesCategory =
          widget.selectedCategory == null || place.category == widget.selectedCategory;
      return matchesCategory && place.matchesSearch(query);
    }).toList();
    final location = widget.currentLocation;
    return location == null ? results : _distanceService.sortNearestFirst(results, location);
  }

  String? _distanceLabel(SafePlace place) {
    final location = widget.currentLocation;
    return location == null ? null : _distanceService.formatDistance(place, location);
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
              hintText: 'Search places or areas',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: widget.isLocating ? null : widget.onEnableDistanceSort,
                icon: widget.isLocating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        widget.currentLocation == null
                            ? Icons.my_location_rounded
                            : Icons.near_me_rounded,
                      ),
                label: Text(
                  widget.isLocating
                      ? 'Finding location...'
                      : widget.currentLocation == null
                          ? 'Sort by distance'
                          : 'Refresh distance',
                ),
              ),
              if (widget.currentLocation != null)
                TextButton(
                  onPressed: widget.onDisableDistanceSort,
                  child: const Text('Turn off'),
                ),
            ],
          ),
          Text(
            widget.currentLocation == null
                ? 'Distance sorting needs device location and manually entered place coordinates.'
                : 'Places without coordinates appear after places with distances.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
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
                onNavigate: () => widget.onNavigatePlace(place),
                onToggleBookmark: () => widget.onToggleBookmark(place),
                distanceLabel: _distanceLabel(place),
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
