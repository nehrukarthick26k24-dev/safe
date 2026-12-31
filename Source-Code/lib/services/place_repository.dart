import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/safe_place.dart';

class PlaceStorageException implements Exception {
  const PlaceStorageException();
}

class PlaceRepository {
  const PlaceRepository();

  static const _storageKey = 'safemate.places.v1';

  Future<List<SafePlace>> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final storedValue = preferences.getString(_storageKey);
      if (storedValue == null) {
        return const [];
      }

      final decoded = jsonDecode(storedValue);
      if (decoded is! List<dynamic>) {
        throw const FormatException('Saved places are not a list.');
      }
      return decoded.map(SafePlace.fromJson).toList(growable: false);
    } on FormatException {
      rethrow;
    } on Exception {
      throw const PlaceStorageException();
    }
  }

  Future<void> save(List<SafePlace> places) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = jsonEncode(places.map((place) => place.toJson()).toList());
      final saved = await preferences.setString(_storageKey, encoded);
      if (!saved) {
        throw const PlaceStorageException();
      }
    } on PlaceStorageException {
      rethrow;
    } on Exception {
      throw const PlaceStorageException();
    }
  }
}
