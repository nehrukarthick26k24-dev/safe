import 'package:url_launcher/url_launcher.dart';

import '../models/safe_place.dart';

class MapNavigationService {
  const MapNavigationService();

  Uri destinationUri(SafePlace place) {
    final coordinateQuery = place.hasCoordinates
        ? '${place.latitude},${place.longitude}'
        : null;
    final addressQuery = [place.name, place.area, place.address]
        .where((part) => part.trim().isNotEmpty)
        .join(', ');
    final mapQuery = coordinateQuery == null
        ? addressQuery
        : '$coordinateQuery (${place.name})';

    return Uri(
      scheme: 'geo',
      path: coordinateQuery ?? '0,0',
      queryParameters: {'q': mapQuery},
    );
  }

  Future<bool> open(SafePlace place) {
    return launchUrl(
      destinationUri(place),
      mode: LaunchMode.externalApplication,
    );
  }
}
