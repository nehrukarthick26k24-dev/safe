# SafeMate

> **Platform:** Android (Flutter)  
> **Status:** Prototype

---

## Description

SafeMate is a Flutter Android app for keeping a personal directory of safety
places. Users enter each place's name, address, and optional notes themselves.
The app starts with empty storage and saves entries locally on the device.

---

## Outcome

- **User flow:** Add, edit, and delete manually entered places.
- **Storage:** Place details are saved locally; no sample records are seeded.
- **Verification:** Widget tests are included; run them with `flutter test`.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3 (`ThemeData`, light/dark themes, responsive layout) |
| **State Management** | Flutter `StatefulWidget` |
| **Local Storage / DB** | `shared_preferences` |
| **Media & Device APIs** | None |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Key Features

- **Manual place entry:** Add a name and address, with optional notes.
- **Local persistence:** Keep the user's entries on the device.
- **Place management:** Edit or remove saved places.
- **Welcoming start:** A branded animated splash and concise first-run
  onboarding with Skip and Get Started.
- **Empty by default:** No demo or predefined locations.

---

## Screenshots

Screenshots will be added after SafeMate has been run on Android. No screenshot
is claimed for this initial scaffold.

---

## App Icon (Optional)

To set a custom Android app icon:
1. Upload a square PNG image to `assets/icon.png` (recommended `1024×1024`).
2. Run inside `Source-Code/`:
   ```bash
   flutter pub get
   dart run flutter_launcher_icons
   ```
3. Rebuild the app/APK.

> **No image?** Just leave it — if `assets/icon.png` isn't added, the default Flutter icon stays as-is and nothing breaks.

---

## Latest Release & APK

- **Version:** `v1.0.0`
- **Build Command:** `flutter build apk --release`
- **APK File:** [`apk/`](apk/) → `apk/<AppName>.apk`
- **Changelog Entry:** See the top section of [CHANGELOG.md](CHANGELOG.md) for the latest release notes and commit progression.

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                # Compiled release APK build output
├── assets/
│   └── screenshots/    # App screenshots embedded in README & documentation
├── .github/skills/     # The single Copilot /commit Agent Skill
├── setup/              # Setup scripts (setup.ps1, setup.sh) & workflow instructions
├── CHANGELOG.md        # Two-commit progression log & release history
└── README.md           # Project overview & latest release documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio / Android SDK & JDK (for Android builds)
- Git

### Run Locally
```bash
# 1. Clone the repository
git clone <your-repo-url>
cd <repo-folder>

# 2. Install Flutter dependencies
cd Source-Code
flutter pub get

# 3. Run the app
flutter run
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
Copy the generated APK from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` into `apk/<AppName>.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | `<PASS / Notes>` |
| Unit & Widget Tests | `flutter test` | `<PASS / X tests passed>` |
| Release Build | `flutter build apk --release` | `<PASS / File size>` |
| Device / Emulator Test | `flutter run` | `<Device model & notes>` |

---

## Limitations & Future Scope

- **Current Limitations:** `<e.g., Local demo data only; no live cloud backend or push notifications yet.>`
- **Future Enhancements:** `<e.g., Cloud sync, authentication, real-time notifications, analytics.>`

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
