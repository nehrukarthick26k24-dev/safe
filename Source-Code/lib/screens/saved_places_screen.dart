import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../theme/app_theme.dart';
import '../widgets/saved_place_card.dart';

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({
    super.key,
    required this.places,
    required this.onAddPlace,
    required this.onEditPlace,
    required this.onNavigatePlace,
    required this.onToggleBookmark,
    required this.onDeletePlace,
  });

  final List<SafePlace> places;
  final VoidCallback onAddPlace;
  final ValueChanged<SafePlace> onEditPlace;
  final ValueChanged<SafePlace> onNavigatePlace;
  final ValueChanged<SafePlace> onToggleBookmark;
  final ValueChanged<SafePlace> onDeletePlace;

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  final _searchController = TextEditingController();
  bool _showBookmarksOnly = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final candidates = _showBookmarksOnly
        ? widget.places.where((place) => place.isBookmarked)
        : widget.places;
    final visiblePlaces = candidates
        .where((place) => place.matchesSearch(_query))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: widget.places.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bookmark_border_rounded,
                          color: AppTheme.purple,
                          size: 34,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No places saved yet',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Places you add manually will appear here.'),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: widget.onAddPlace,
                          icon: const Icon(Icons.add),
                          label: const Text('Add place'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Text(
                  'Your saved places',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Search and manage places you entered manually.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('saved-place-search'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search saved places',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear saved-place search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All places'),
                      selected: !_showBookmarksOnly,
                      onSelected: (_) => setState(() => _showBookmarksOnly = false),
                    ),
                    ChoiceChip(
                      label: const Text('Bookmarks'),
                      selected: _showBookmarksOnly,
                      onSelected: (_) => setState(() => _showBookmarksOnly = true),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _showBookmarksOnly
                      ? '${visiblePlaces.length} bookmarked ${visiblePlaces.length == 1 ? 'place' : 'places'}'
                      : _query.trim().isEmpty
                          ? '${widget.places.length} ${widget.places.length == 1 ? 'place' : 'places'} saved on this device'
                          : '${visiblePlaces.length} matching ${visiblePlaces.length == 1 ? 'place' : 'places'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                if (visiblePlaces.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            _query.trim().isNotEmpty
                                ? Icons.search_off_rounded
                                : Icons.bookmark_border_rounded,
                            color: AppTheme.purple,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _query.trim().isNotEmpty
                                ? 'No saved places match this search'
                                : 'No bookmarked places yet',
                          ),
                          const SizedBox(height: 8),
                          if (_query.trim().isNotEmpty)
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              child: const Text('Clear search'),
                            )
                          else ...[
                            const Text('Bookmark places you use often to find them here.'),
                            TextButton(
                              onPressed: () => setState(() => _showBookmarksOnly = false),
                              child: const Text('Show all places'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  for (final place in visiblePlaces)
                    SavedPlaceCard(
                      place: place,
                      onTap: () => widget.onEditPlace(place),
                      onNavigate: () => widget.onNavigatePlace(place),
                      onToggleBookmark: () => widget.onToggleBookmark(place),
                      onDelete: () => widget.onDeletePlace(place),
                    ),
              ],
            ),
      floatingActionButton: widget.places.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: 'Add place',
              onPressed: widget.onAddPlace,
              child: const Icon(Icons.add),
            ),
    );
  }
}
