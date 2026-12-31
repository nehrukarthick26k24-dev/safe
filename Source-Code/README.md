# SafeMate

SafeMate is an Android app for a private, locally stored directory of places
entered by the user. It starts with empty storage and contains no sample or
predefined place records.

## Project structure

- `lib/models/` — place model and JSON serialization.
- `lib/services/` — SQLite persistence and migration, opt-in device location, distance sorting, and external map navigation.
- `lib/screens/` — animated splash, onboarding, four-tab dashboard, category exploration, saved places, profile, emergency guidance, and manual place details form.
- `lib/theme/` — light and dark Material 3 themes.
- `android/` — Android application configuration and Flutter entry point.
- `test/` — widget tests for onboarding, empty state, validation, manual entry, search, emergency-call confirmation, and navigation.

## Run and verify

From this directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Place details are stored in a local SQLite database and persist across app
restarts. Existing place records in SharedPreferences are imported once into
SQLite; SharedPreferences remains only for the onboarding-complete setting.

Users can manually add, edit, and delete place details, including optional
opening hours and personal notes. Places are saved locally, and users can
search this list, delete entries, and bookmark frequently used places. Search
matches names, areas, addresses, categories, hours, and notes. Users can also
filter to bookmarks. Optional latitude and longitude values are entered
manually; no place data is seeded or geocoded.

Enter an optional area or locality for each place. Home and Explore search
matches those manually entered area names along with place names and addresses.
Explore can request device location after showing an explanation and asking the
user to continue. Distance sorting keeps that current location in memory only
and sorts places with manually entered coordinates first. Map actions open an
external map app using coordinates when available, or the manually entered
place details otherwise. There is no live nearby lookup. Emergency access
provides safety guidance and, after an in-app confirmation, opens the phone
dialer with 112. Android may require another tap in the dialer to place the
call. SafeMate does not call automatically or share location.

Place categories include police booths, help desks, and well-lit public places;
the app provides category labels only and does not prefill any locations.

## Android release notes

The Android application ID is `com.example.safemate`; replace it with an
organization-owned ID before publishing if this is not the final package name.
Compile, minimum, and target SDK versions follow the installed Flutter SDK.
The current release build uses the debug signing key and is not suitable for
publishing; configure a private release keystore outside source control first.
The app requests foreground coarse/fine location only and does not request
direct-call permission.
