import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/geo_coordinates.dart';

enum LocationFailure {
  permissionDenied,
  permissionDeniedForever,
  servicesDisabled,
  timedOut,
}

class LocationAccessException implements Exception {
  const LocationAccessException(this.failure);

  final LocationFailure failure;
}

class DeviceLocationService {
  const DeviceLocationService();

  Future<GeoCoordinates> getCurrentCoordinates() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationAccessException(LocationFailure.servicesDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        throw const LocationAccessException(LocationFailure.permissionDeniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        throw const LocationAccessException(LocationFailure.permissionDenied);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GeoCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationAccessException {
      rethrow;
    } on LocationServiceDisabledException {
      throw const LocationAccessException(LocationFailure.servicesDisabled);
    } on PermissionDeniedException {
      throw const LocationAccessException(LocationFailure.permissionDenied);
    } on TimeoutException {
      throw const LocationAccessException(LocationFailure.timedOut);
    }
  }
}
