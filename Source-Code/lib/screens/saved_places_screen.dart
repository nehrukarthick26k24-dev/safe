import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../theme/app_theme.dart';
import '../widgets/saved_place_card.dart';

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({
    super.key,
    required this.places,
    required this.onAddPlace,
    required this.onEditPlace,
    required this.onDeletePlace,
  });

  final List<SafePlace> places;
  final VoidCallback onAddPlace;
  final ValueChanged<SafePlace> onEditPlace;
  final ValueChanged<SafePlace> onDeletePlace;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: places.isEmpty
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
                          onPressed: onAddPlace,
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
                  '${places.length} ${places.length == 1 ? 'place' : 'places'} saved on this device',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                for (final place in places)
                  SavedPlaceCard(
                    place: place,
                    onTap: () => onEditPlace(place),
                    onDelete: () => onDeletePlace(place),
                  ),
              ],
            ),
      floatingActionButton: places.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: 'Add place',
              onPressed: onAddPlace,
              child: const Icon(Icons.add),
            ),
    );
  }
}
