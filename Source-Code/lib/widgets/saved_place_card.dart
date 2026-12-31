import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../theme/app_theme.dart';
import 'place_category_icon.dart';

class SavedPlaceCard extends StatelessWidget {
  const SavedPlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.onNavigate,
    this.onToggleBookmark,
    this.onDelete,
    this.distanceLabel,
  });

  final SafePlace place;
  final VoidCallback onTap;
  final VoidCallback? onNavigate;
  final VoidCallback? onToggleBookmark;
  final VoidCallback? onDelete;
  final String? distanceLabel;

  @override
  Widget build(BuildContext context) {
    final distance = distanceLabel;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        leading: CircleAvatar(
          backgroundColor: AppTheme.softPink,
          child: Icon(placeCategoryIcon(place.category), color: AppTheme.navy),
        ),
        title: Text(
          place.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (place.area.isNotEmpty) ...[
                Text(
                  place.area,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 3),
              ],
              Text(place.address),
              if (place.openingHours.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 15),
                      const SizedBox(width: 5),
                      Expanded(child: Text('Hours: ${place.openingHours}')),
                    ],
                  ),
                ),
              const SizedBox(height: 7),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9F8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      place.category,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (distance != null)
                    Text(
                      distance,
                      style: const TextStyle(
                        color: AppTheme.purple,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (place.notes.isNotEmpty)
                    Text(
                      'Notes: ${place.notes}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ],
          ),
        ),
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onNavigate != null)
              IconButton(
                tooltip: 'Open in maps',
                onPressed: onNavigate,
                icon: const Icon(Icons.directions_outlined),
              ),
            if (onToggleBookmark != null)
              IconButton(
                tooltip: place.isBookmarked
                    ? 'Remove bookmark from ${place.name}'
                    : 'Bookmark ${place.name} for frequent use',
                onPressed: onToggleBookmark,
                icon: Icon(
                  place.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: place.isBookmarked ? AppTheme.purple : null,
                ),
              ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Delete ${place.name}',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              )
            else if (onNavigate == null)
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
