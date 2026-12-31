import 'package:flutter/material.dart'
    show CircularProgressIndicator, DropdownButtonFormField, Icons, Key, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safemate/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'safemate.onboarding.complete': true,
    });
  });

  testWidgets('starts empty and saves a manually entered place', (tester) async {
    await _launchApp(tester);

    expect(find.text('No places saved yet'), findsOneWidget);
    await tester.tap(find.text('Add place'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('place-name')), 'My place');
    await tester.enterText(find.byKey(const Key('place-address')), '12 Sample Road');
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    expect(find.text('My place'), findsOneWidget);
    expect(find.text('12 Sample Road'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const SafeMateApp());
    await tester.pumpAndSettle();
    expect(find.text('My place'), findsOneWidget);
  });

  testWidgets('manually edits and deletes a saved place', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.text('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-name')), 'My place');
    await tester.enterText(find.byKey(const Key('place-address')), '12 Sample Road');
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save place'));
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('My place'));
    await tester.pumpAndSettle();
    expect(find.text('Edit place'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('place-name')), 'Updated place');
    await tester.enterText(find.byKey(const Key('place-address')), '24 Example Avenue');
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Updated place'), findsOneWidget);
    expect(find.text('24 Example Avenue'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Updated place'));
    await tester.pumpAndSettle();
    expect(find.text('Delete place?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No places saved yet'), findsOneWidget);
  });

  testWidgets('requires a place name and address', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.text('Add place'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    expect(find.text('Enter this detail.'), findsNWidgets(2));
    expect(find.text('Choose a category.'), findsOneWidget);
  });

  testWidgets('place form offers the requested safety categories', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.text('Add place'));
    await tester.pumpAndSettle();

    final categories = tester
        .widget<DropdownButtonFormField<String>>(find.byKey(const Key('place-category')))
        .items
        ?.map((item) => item.value)
        .toList();
    expect(
      categories,
      containsAll(['Police booths', 'Help desks', 'Well-lit public places']),
    );
  });

  testWidgets('search, category browsing, and navigation use manual places', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.text('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-name')), 'Manual clinic');
    await tester.enterText(find.byKey(const Key('place-address')), '12 Sample Road');
    await tester.tap(find.byKey(const Key('place-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medical').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('home-place-search')), 'clinic');
    expect(find.text('Manual clinic'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('home-place-search')), 'no match');
    expect(find.text('No matching places'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Medical · 1'));
    await tester.pumpAndSettle();
    expect(find.text('Explore place categories'), findsOneWidget);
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
    expect(find.textContaining('SafeMate does not place calls'), findsOneWidget);
  });

  testWidgets('onboarding explains features and Skip opens the empty list', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SafeMateApp());
    expect(find.byIcon(Icons.health_and_safety_rounded), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Build your own list'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('No places saved yet'), findsOneWidget);
  });

  testWidgets('Get Started completes the final onboarding page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SafeMateApp());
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

    expect(find.text('No places saved yet'), findsOneWidget);
  });
}

Future<void> _launchApp(WidgetTester tester) async {
  await tester.pumpWidget(const SafeMateApp());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}
