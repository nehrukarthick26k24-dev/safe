# SafeMate

SafeMate is an Android app for a private, locally stored directory of places
entered by the user. It starts with empty storage and contains no sample or
predefined place records.

## Project structure

- `lib/models/` — place model and JSON serialization.
- `lib/services/` — local persistence for user-entered places.
- `lib/screens/` — animated splash, onboarding, four-tab dashboard, category exploration, saved places, profile, emergency guidance, and manual entry/edit form.
- `lib/theme/` — light and dark Material 3 themes.
- `android/` — Android application configuration and Flutter entry point.
- `test/` — widget tests for onboarding, empty state, validation, manual entry, search, and navigation.

## Run and verify

From this directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Place details are stored on-device with the existing `shared_preferences`
dependency.

Users can manually add, edit, and delete place details.
The Home and Explore screens search and filter only places you enter manually.
There is no live nearby lookup. Emergency access displays guidance only; the app
does not place calls or share location.

Place categories include police booths, help desks, and well-lit public places;
the app provides category labels only and does not prefill any locations.
