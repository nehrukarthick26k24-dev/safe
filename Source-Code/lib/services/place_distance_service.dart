import 'package:geolocator/geolocator.dart';

import '../models/geo_coordinates.dart';
import '../models/safe_place.dart';

class PlaceDistanceService {
  const PlaceDistanceService();

  double? distanceInMeters(SafePlace place, GeoCoordinates origin) {
    final latitude = place.latitude;
    final longitude = place.longitude;
    if (latitude == null || longitude == null) return null;
    return Geolocator.distanceBetween(
      origin.latitude,
      origin.longitude,
      latitude,
      longitude,
    );
  }

  List<SafePlace> sortNearestFirst(
    Iterable<SafePlace> places,
    GeoCoordinates origin,
  ) {
    final indexedPlaces = places.toList().asMap().entries.toList();
    indexedPlaces.sort((first, second) {
      final firstDistance = distanceInMeters(first.value, origin);
      final secondDistance = distanceInMeters(second.value, origin);
      if (firstDistance == null && secondDistance == null) {
        return first.key.compareTo(second.key);
      }
      if (firstDistance == null) return 1;
      if (secondDistance == null) return -1;
      return firstDistance.compareTo(secondDistance);
    });
    return indexedPlaces.map((entry) => entry.value).toList();
  }

  String? formatDistance(SafePlace place, GeoCoordinates origin) {
    final distance = distanceInMeters(place, origin);
    if (distance == null) return null;
    if (distance < 1000) return '${distance.round()} m away';
    return '${(distance / 1000).toStringAsFixed(1)} km away';
  }
}
