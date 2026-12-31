import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../theme/app_theme.dart';
import '../widgets/safe_mate_logo.dart';
import '../widgets/saved_place_card.dart';
import '../widgets/place_category_icon.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.places,
    required this.onAddPlace,
    required this.onEditPlace,
    required this.onNavigatePlace,
    required this.onToggleBookmark,
    required this.onExploreCategory,
    required this.onEmergencyAccess,
  });

  final List<SafePlace> places;
  final VoidCallback onAddPlace;
  final ValueChanged<SafePlace> onEditPlace;
  final ValueChanged<SafePlace> onNavigatePlace;
  final ValueChanged<SafePlace> onToggleBookmark;
  final ValueChanged<String?> onExploreCategory;
  final VoidCallback onEmergencyAccess;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SafePlace> get _matchingPlaces {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.places.take(3).toList();
    return widget.places.where((place) => place.matchesSearch(query)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isSearching = _query.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            SafeMateLogo(size: 38),
            SizedBox(width: 11),
            Text(
              'SafeMate',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.3),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Add place',
            onPressed: widget.onAddPlace,
            icon: const Icon(Icons.add_location_alt_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _DashboardBanner(placeCount: widget.places.length),
          const SizedBox(height: 18),
          TextField(
            key: const Key('home-place-search'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search places or areas',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: isSearching
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          _EmergencyCard(onPressed: widget.onEmergencyAccess),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Explore categories',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              TextButton(
                onPressed: () => widget.onExploreCategory(null),
                child: const Text('Explore'),
              ),
            ],
          ),
          Text(
            'Categories filter places you enter; live nearby search is not enabled.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: SafePlace.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = SafePlace.categories[index];
                final count = widget.places.where((place) => place.category == category).length;
                return ActionChip(
                  avatar: Icon(placeCategoryIcon(category), size: 17),
                  label: Text('$category · $count'),
                  onPressed: () => widget.onExploreCategory(category),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  isSearching ? 'SEARCH RESULTS' : 'SAVED PLACES',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                ),
              ),
              if (!isSearching && widget.places.isNotEmpty)
                TextButton(
                  onPressed: () => widget.onExploreCategory(null),
                  child: const Text('View all'),
                ),
            ],
          ),
          if (_matchingPlaces.isEmpty)
            _NoMatches(
              isSearching: isSearching,
              onAddPlace: widget.onAddPlace,
            )
          else
            for (final place in _matchingPlaces)
              SavedPlaceCard(
                place: place,
                onTap: () => widget.onEditPlace(place),
                onNavigate: () => widget.onNavigatePlace(place),
                onToggleBookmark: () => widget.onToggleBookmark(place),
              ),
        ],
      ),
    );
  }
}

class _DashboardBanner extends StatelessWidget {
  const _DashboardBanner({required this.placeCount});

  final int placeCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.navy, Color(0xFF43316E), AppTheme.purple],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SafeMateLogo(size: 46, onDarkBackground: true),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0x24FFFFFF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '$placeCount SAVED',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Feel more prepared.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Keep the places you choose organized in one private list.',
            style: TextStyle(color: Color(0xFFE9E4F6), height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.softPink,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.emergency_outlined, color: AppTheme.navy),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency access',
                      style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Safety guidance and 112 call option',
                      style: TextStyle(color: AppTheme.navy, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: AppTheme.navy, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches({
    required this.isSearching,
    required this.onAddPlace,
  });

  final bool isSearching;
  final VoidCallback onAddPlace;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              isSearching ? Icons.search_off_rounded : Icons.place_outlined,
              color: AppTheme.purple,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(isSearching ? 'No matching places' : 'No places saved yet'),
            if (!isSearching) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onAddPlace,
                icon: const Icon(Icons.add),
                label: const Text('Add place'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
