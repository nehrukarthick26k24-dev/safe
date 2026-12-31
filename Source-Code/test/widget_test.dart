import 'dart:convert';

import 'package:material_ui/material_ui.dart'
    show
        CircularProgressIndicator,
        Icons,
        Key,
        ListView,
        MaterialApp,
        Scrollable,
        SingleChildScrollView,
        SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:safemate/app.dart';
import 'package:safemate/models/geo_coordinates.dart';
import 'package:safemate/models/safe_place.dart';
import 'package:safemate/screens/emergency_information_screen.dart';
import 'package:safemate/screens/home_shell.dart';
import 'package:safemate/services/device_location_service.dart';
import 'package:safemate/services/map_navigation_service.dart';
import 'package:safemate/services/place_distance_service.dart';
import 'package:safemate/services/place_repository.dart';

var _testDatabaseSequence = 0;
late String _testDatabaseName;
late List<SafePlace> _testStoredPlaces;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() {
    _testDatabaseName =
        'safemate_test_${DateTime.now().microsecondsSinceEpoch}_${_testDatabaseSequence++}.db';
    _testStoredPlaces = [];
    SharedPreferences.setMockInitialValues({
      'safemate.onboarding.complete': true,
    });
  });

  testWidgets('starts empty and saves a manually entered place', (
    tester,
  ) async {
    await _launchApp(tester);

    expect(find.text('0 SAVED'), findsOneWidget);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('place-name')), 'My place');
    await tester.enterText(
      find.byKey(const Key('place-address')),
      '12 Sample Road',
    );
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    await _scrollHomeToBottom(tester);
    expect(find.text('My place'), findsOneWidget);
    expect(find.text('12 Sample Road'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();
    await _scrollHomeToBottom(tester);
    expect(find.text('My place'), findsOneWidget);
  });

  testWidgets('emergency 112 dialer requires confirmation', (tester) async {
    Uri? requestedUri;
    await tester.pumpWidget(
      MaterialApp(
        home: EmergencyInformationScreen(
          openDialer: (uri) async {
            requestedUri = uri;
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('call-emergency-112')));
    await tester.pumpAndSettle();
    expect(find.text('Call emergency services?'), findsOneWidget);
    expect(requestedUri, isNull);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(requestedUri, isNull);

    await tester.tap(find.byKey(const Key('call-emergency-112')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open dialer'));
    await tester.pumpAndSettle();
    expect(requestedUri, Uri(scheme: 'tel', path: '112'));
  });

  testWidgets('shows an actionable error if the emergency dialer cannot open', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EmergencyInformationScreen(openDialer: (_) async => false),
      ),
    );

    await tester.tap(find.byKey(const Key('call-emergency-112')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open dialer'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not open the phone dialer. Use your device’s emergency call option.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('emergency access opens the emergency information screen', (
    tester,
  ) async {
    await _launchApp(tester);

    await tester.tap(find.text('Emergency access'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency information'), findsOneWidget);
    expect(find.byKey(const Key('call-emergency-112')), findsOneWidget);
  });

  testWidgets('manually edits and deletes a saved place', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-name')), 'My place');
    await tester.enterText(
      find.byKey(const Key('place-address')),
      '12 Sample Road',
    );
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('place-opening-hours')));
    await tester.enterText(
      find.byKey(const Key('place-opening-hours')),
      'Weekdays 09:00-17:00',
    );
    await tester.ensureVisible(find.byKey(const Key('place-notes')));
    await tester.enterText(
      find.byKey(const Key('place-notes')),
      'Use the side entrance',
    );
    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('saved-place-search')),
      'not a saved place',
    );
    await tester.pumpAndSettle();
    expect(find.text('No saved places match this search'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('saved-place-search')),
      'Weekdays',
    );
    await tester.pumpAndSettle();
    expect(find.text('My place'), findsOneWidget);
    await tester.tap(find.text('My place'));
    await tester.pumpAndSettle();
    expect(find.text('Edit place'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('place-name')),
      'Updated place',
    );
    await tester.enterText(
      find.byKey(const Key('place-address')),
      '24 Example Avenue',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Updated place'), findsOneWidget);
    expect(find.text('24 Example Avenue'), findsOneWidget);
    expect(find.text('Hours: Weekdays 09:00-17:00'), findsOneWidget);
    expect(find.text('Notes: Use the side entrance'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Updated place'));
    await tester.pumpAndSettle();
    expect(find.text('Delete place?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No places saved yet'), findsOneWidget);
  });

  testWidgets('bookmarks a place for frequent use and persists the bookmark', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('place-name')),
      'Frequent stop',
    );
    await tester.enterText(
      find.byKey(const Key('place-address')),
      '12 Sample Road',
    );
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    await _scrollHomeToBottom(tester);
    await tester.tap(find.byTooltip('Bookmark Frequent stop for frequent use'));
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('Remove bookmark from Frequent stop'),
      findsOneWidget,
    );

    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Frequent stop'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();
    await _scrollHomeToBottom(tester);
    expect(
      find.byTooltip('Remove bookmark from Frequent stop'),
      findsOneWidget,
    );
  });

  testWidgets('requires a place name and address', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();

    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    expect(find.text('Enter this detail.'), findsNWidgets(2));
    expect(find.text('Choose a category.'), findsOneWidget);
  });

  testWidgets('coordinate entry requires a complete valid pair', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-name')), 'Manual place');
    await tester.enterText(
      find.byKey(const Key('place-address')),
      '12 Sample Road',
    );
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('place-latitude')));
    await tester.enterText(find.byKey(const Key('place-latitude')), '95');
    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();
    expect(find.text('Enter both coordinates.'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('place-longitude')));
    await tester.enterText(find.byKey(const Key('place-longitude')), '181');
    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a latitude from -90 to 90.'), findsOneWidget);
    expect(find.text('Enter a longitude from -180 to 180.'), findsOneWidget);
  });

  testWidgets('place form offers the requested safety categories', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    expect(find.text('Police booths'), findsOneWidget);
    expect(find.text('Help desks'), findsOneWidget);
    expect(find.text('Well-lit public places'), findsOneWidget);
  });

  test('older saved places without optional details remain readable', () {
    final place = SafePlace.fromJson(<String, dynamic>{
      'id': 'legacy-place',
      'name': 'Legacy place',
      'address': '12 Sample Road',
      'notes': '',
      'category': 'Medical',
    });

    expect(place.area, isEmpty);
    expect(place.openingHours, isEmpty);
    expect(place.hasCoordinates, isFalse);
    expect(place.isBookmarked, isFalse);
    expect(place.matchesSearch('sample road'), isTrue);
  });

  test('migrates existing manually saved places into SQLite once', () async {
    SharedPreferences.setMockInitialValues({
      'safemate.places.v1': jsonEncode([
        {
          'id': 'legacy-place',
          'name': 'Legacy place',
          'address': '12 Sample Road',
          'area': 'North End',
          'notes': 'Use side entrance',
          'category': 'Help desks',
          'openingHours': 'Weekdays 09:00-17:00',
          'latitude': 40.1,
          'longitude': -74.2,
          'isBookmarked': true,
        },
      ]),
    });
    final repository = PlaceRepository(databaseName: _testDatabaseName);

    final migratedPlaces = await repository.load();
    final preferences = await SharedPreferences.getInstance();

    expect(migratedPlaces, hasLength(1));
    expect(migratedPlaces.single.name, 'Legacy place');
    expect(migratedPlaces.single.notes, 'Use side entrance');
    expect(migratedPlaces.single.isBookmarked, isTrue);
    expect(preferences.containsKey('safemate.places.v1'), isFalse);
    expect((await repository.load()).single.id, 'legacy-place');
  });

  test('SQLite saves and reloads manually entered place details', () async {
    final repository = PlaceRepository(databaseName: _testDatabaseName);
    const place = SafePlace(
      id: 'sqlite-place',
      name: 'Manual help desk',
      area: 'North End',
      address: '12 Sample Road',
      notes: 'Use the side entrance',
      category: 'Help desks',
      openingHours: 'Weekdays 09:00-17:00',
      latitude: 40.1,
      longitude: -74.2,
      isBookmarked: true,
    );

    await repository.save([place]);
    final saved = (await repository.load()).single;

    expect(saved.name, place.name);
    expect(saved.area, place.area);
    expect(saved.address, place.address);
    expect(saved.notes, place.notes);
    expect(saved.category, place.category);
    expect(saved.openingHours, place.openingHours);
    expect(saved.latitude, place.latitude);
    expect(saved.longitude, place.longitude);
    expect(saved.isBookmarked, isTrue);
  });

  test('opening hours and coordinates survive storage serialization', () {
    const place = SafePlace(
      id: 'public-place',
      name: 'Manual place',
      address: '12 Sample Road',
      area: 'North End',
      notes: 'Use side entrance',
      category: 'Help desks',
      openingHours: 'Weekdays 09:00-17:00',
      latitude: 40.1,
      longitude: -74.2,
      isBookmarked: true,
    );

    final restored = SafePlace.fromJson(place.toJson());

    expect(restored.openingHours, 'Weekdays 09:00-17:00');
    expect(restored.latitude, 40.1);
    expect(restored.longitude, -74.2);
    expect(restored.notes, 'Use side entrance');
    expect(restored.isBookmarked, isTrue);
  });

  test('distance sorting places coordinated places first, nearest first', () {
    const origin = GeoCoordinates(latitude: 40, longitude: -74);
    const near = SafePlace(
      id: 'near',
      name: 'Near',
      address: 'Near address',
      notes: '',
      category: 'Other',
      latitude: 40.001,
      longitude: -74,
    );
    const far = SafePlace(
      id: 'far',
      name: 'Far',
      address: 'Far address',
      notes: '',
      category: 'Other',
      latitude: 40.02,
      longitude: -74,
    );
    const noCoordinates = SafePlace(
      id: 'unknown',
      name: 'Unknown',
      address: 'Unknown address',
      notes: '',
      category: 'Other',
    );
    const distanceService = PlaceDistanceService();

    final sorted = distanceService.sortNearestFirst([
      far,
      noCoordinates,
      near,
    ], origin);

    expect(sorted.map((place) => place.name), ['Near', 'Far', 'Unknown']);
  });

  testWidgets(
    'location is requested only after the user accepts the explanation',
    (tester) async {
      const place = SafePlace(
        id: 'manual-place',
        name: 'Manual place',
        address: '12 Sample Road',
        notes: '',
        category: 'Other',
        latitude: 40.1,
        longitude: -74.2,
      );
      final locationService = _FakeLocationService(
        const GeoCoordinates(latitude: 40, longitude: -74),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SafeMateShell(
            repository: _FakePlaceRepository([place]),
            locationService: locationService,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explore').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sort by distance'));
      await tester.pumpAndSettle();

      expect(find.text('Use your location?'), findsOneWidget);
      expect(locationService.requestCount, 0);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(locationService.requestCount, 0);

      await tester.tap(find.text('Sort by distance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(locationService.requestCount, 1);
      expect(find.text('Turn off'), findsOneWidget);
    },
  );

  test('map destination uses coordinates or the manually entered address', () {
    const navigation = MapNavigationService();
    const withCoordinates = SafePlace(
      id: 'coordinate-place',
      name: 'Manual place',
      address: '12 Sample Road',
      area: 'North End',
      notes: '',
      category: 'Other',
      latitude: 40.1,
      longitude: -74.2,
    );
    const withoutCoordinates = SafePlace(
      id: 'address-place',
      name: 'Manual place',
      address: '12 Sample Road',
      area: 'North End',
      notes: '',
      category: 'Other',
    );

    final coordinateUri = navigation.destinationUri(withCoordinates);
    final addressUri = navigation.destinationUri(withoutCoordinates);
    expect(coordinateUri.scheme, 'geo');
    expect(coordinateUri.path, '40.1,-74.2');
    expect(coordinateUri.queryParameters['q'], '40.1,-74.2 (Manual place)');
    expect(addressUri.path, '0,0');
    expect(
      addressUri.queryParameters['q'],
      'Manual place, North End, 12 Sample Road',
    );
  });

  testWidgets('search, category browsing, and navigation use manual places', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byTooltip('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('place-name')),
      'Manual clinic',
    );
    await tester.enterText(find.byKey(const Key('place-area')), 'North End');
    await tester.enterText(
      find.byKey(const Key('place-address')),
      '12 Sample Road',
    );
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await _scrollFormToBottom(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('home-place-search')),
      'north end',
    );
    await tester.pumpAndSettle();
    await _scrollHomeToBottom(tester);
    expect(find.text('Manual clinic'), findsOneWidget);
    await _scrollHomeToTop(tester);
    await tester.enterText(
      find.byKey(const Key('home-place-search')),
      'clinic',
    );
    await tester.pumpAndSettle();
    await _scrollHomeToBottom(tester);
    expect(find.text('Manual clinic'), findsOneWidget);
    await _scrollHomeToTop(tester);
    await tester.enterText(
      find.byKey(const Key('home-place-search')),
      'no match',
    );
    await tester.pumpAndSettle();
    await _scrollHomeToBottom(tester);
    expect(find.text('No matching places'), findsOneWidget);
    await _scrollHomeToTop(tester);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Medical · 1'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Medical · 1'));
    await tester.pumpAndSettle();
    expect(find.text('Explore place categories'), findsOneWidget);
    final exploreList = find
        .ancestor(
          of: find.text('Explore place categories'),
          matching: find.byType(ListView),
        )
        .first;
    await tester.enterText(
      find.byKey(const Key('explore-place-search')),
      'north end',
    );
    await tester.pumpAndSettle();
    await tester.drag(exploreList, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Manual clinic'), findsOneWidget);

    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    expect(find.text('Saved places'), findsOneWidget);
    expect(find.text('Manual clinic'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Your SafeMate'), findsOneWidget);
    await tester.tap(find.text('Emergency access'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Call 112 where available'), findsOneWidget);
  });

  testWidgets('onboarding explains features and Skip opens the empty list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_testApp());
    expect(find.byIcon(Icons.health_and_safety_rounded), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Build your own list'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await _expectHomeEmpty(tester);
  });

  testWidgets('Get Started completes the final onboarding page', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_testApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Keep helpful details'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Manage it anytime'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await _expectHomeEmpty(tester);
  });
}

Future<void> _launchApp(WidgetTester tester) async {
  await tester.pumpWidget(_testApp());
  await tester.pump(const Duration(seconds: 2));
  for (var attempt = 0; attempt < 100; attempt++) {
    if (find.byKey(const Key('home-place-search')).evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.byKey(const Key('home-place-search')), findsOneWidget);
}

Future<void> _expectHomeEmpty(WidgetTester tester) async {
  await _scrollHomeToBottom(tester);
  expect(find.text('No places saved yet'), findsOneWidget);
}

Future<void> _scrollHomeToBottom(WidgetTester tester) async {
  final homeList = find
      .ancestor(
        of: find.byKey(const Key('home-place-search')),
        matching: find.byType(ListView),
      )
      .first;
  await tester.drag(homeList, const Offset(0, -800));
  await tester.pumpAndSettle();
}

Future<void> _scrollHomeToTop(WidgetTester tester) async {
  final homeList = find.byType(ListView).first;
  await tester.drag(homeList, const Offset(0, 800));
  await tester.pumpAndSettle();
}

Future<void> _scrollFormToBottom(WidgetTester tester) async {
  await tester.drag(
    find.byType(SingleChildScrollView).last,
    const Offset(0, -900),
  );
  await tester.pumpAndSettle();
}

SafeMateApp _testApp() {
  return SafeMateApp(placeRepository: _FakePlaceRepository(_testStoredPlaces));
}

class _FakePlaceRepository extends PlaceRepository {
  _FakePlaceRepository(this.places) : super(databaseName: 'unused_fake.db');

  final List<SafePlace> places;

  @override
  Future<List<SafePlace>> load() async => places;

  @override
  Future<void> save(List<SafePlace> places) async {
    this.places
      ..clear()
      ..addAll(places);
  }
}

class _FakeLocationService extends DeviceLocationService {
  _FakeLocationService(this.coordinates);

  final GeoCoordinates coordinates;
  int requestCount = 0;

  @override
  Future<GeoCoordinates> getCurrentCoordinates() async {
    requestCount++;
    return coordinates;
  }
}
