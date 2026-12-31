import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/safe_place.dart';

class PlaceStorageException implements Exception {
  const PlaceStorageException();
}

class PlaceRepository {
  PlaceRepository({this.databaseName = 'safemate.db'});

  static const _placesTable = 'places';
  static const _migrationsTable = 'storage_migrations';
  static const _legacyPlacesKey = 'safemate.places.v1';
  static const _legacyMigrationKey = 'shared_preferences_places_v1';

  final String databaseName;
  Future<Database>? _databaseFuture;

  Future<Database> get _database => _databaseFuture ??= _openDatabase();

  Future<List<SafePlace>> load() async {
    try {
      final database = await _database;
      await _migrateLegacyPlaces(database);
      final rows = await database.query(_placesTable, orderBy: 'rowid ASC');
      return rows.map(_placeFromRow).toList(growable: false);
    } on FormatException {
      rethrow;
    } on Exception {
      throw const PlaceStorageException();
    }
  }

  Future<void> save(List<SafePlace> places) async {
    try {
      final database = await _database;
      await _migrateLegacyPlaces(database);
      await database.transaction((transaction) async {
        await transaction.delete(_placesTable);
        for (final place in places) {
          await transaction.insert(
            _placesTable,
            _rowFor(place),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
    } on PlaceStorageException {
      rethrow;
    } on Exception {
      throw const PlaceStorageException();
    }
  }

  Future<Database> _openDatabase() async {
    final databasePath = path.join(await getDatabasesPath(), databaseName);
    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_placesTable (
            id TEXT PRIMARY KEY NOT NULL,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            notes TEXT NOT NULL,
            category TEXT NOT NULL,
            area TEXT NOT NULL DEFAULT '',
            opening_hours TEXT NOT NULL DEFAULT '',
            latitude REAL,
            longitude REAL,
            is_bookmarked INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await database.execute('''
          CREATE TABLE $_migrationsTable (
            migration_key TEXT PRIMARY KEY NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> _migrateLegacyPlaces(Database database) async {
    final completed = await database.query(
      _migrationsTable,
      columns: ['migration_key'],
      where: 'migration_key = ?',
      whereArgs: [_legacyMigrationKey],
      limit: 1,
    );
    if (completed.isNotEmpty) return;

    final preferences = await SharedPreferences.getInstance();
    final storedValue = preferences.getString(_legacyPlacesKey);
    final legacyPlaces = <SafePlace>[];
    if (storedValue != null) {
      final decoded = jsonDecode(storedValue);
      if (decoded is! List<dynamic>) {
        throw const FormatException('Saved places are not a list.');
      }
      legacyPlaces.addAll(decoded.map(SafePlace.fromJson));
    }

    await database.transaction((transaction) async {
      final migration = await transaction.query(
        _migrationsTable,
        columns: ['migration_key'],
        where: 'migration_key = ?',
        whereArgs: [_legacyMigrationKey],
        limit: 1,
      );
      if (migration.isNotEmpty) return;

      for (final place in legacyPlaces) {
        await transaction.insert(_placesTable, _rowFor(place));
      }
      await transaction.insert(
        _migrationsTable,
        {'migration_key': _legacyMigrationKey},
      );
    });

    if (storedValue != null) {
      await preferences.remove(_legacyPlacesKey);
    }
  }

  Map<String, Object?> _rowFor(SafePlace place) => {
        'id': place.id,
        'name': place.name,
        'address': place.address,
        'notes': place.notes,
        'category': place.category,
        'area': place.area,
        'opening_hours': place.openingHours,
        'latitude': place.latitude,
        'longitude': place.longitude,
        'is_bookmarked': place.isBookmarked ? 1 : 0,
      };

  SafePlace _placeFromRow(Map<String, Object?> row) {
    return SafePlace.fromJson(<String, dynamic>{
      'id': row['id'],
      'name': row['name'],
      'address': row['address'],
      'notes': row['notes'],
      'category': row['category'],
      'area': row['area'],
      'openingHours': row['opening_hours'],
      'latitude': row['latitude'],
      'longitude': row['longitude'],
      'isBookmarked': row['is_bookmarked'] == 1,
    });
  }
}
