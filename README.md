# Baseerah Software Subscription Management System (BSSMS)

An academic Flutter/Dart prototype for managing internal software subscriptions.
The brand and service names are contextual examples. Fees are illustrative, not
live prices. The app uses simulated accounts and does not connect to Baseerah,
a payment system, Firebase or an external database.

## Run on your computer (Android Studio / Windows)

1. Extract the ZIP completely. Open the extracted `bssms` folder in Android
   Studio using **File > Open** (not the nested android folder).
2. Open the Terminal in Android Studio and run `flutter pub get`.
3. Choose **Windows (desktop)** in the device dropdown, or an Android emulator.
   Press Run (green triangle) with `lib/main.dart` as the entry point.

If your Flutter SDK is older or you encounter Gradle/platform compatibility issues,
double-click **prepare_local.bat**. It creates a fresh **bssms_ready** folder
beside the extracted project using your own installed Flutter SDK, copies the
application files and installs dependencies. Open that new folder instead.
The original project is untouched.

Manual alternative: run these commands from a parent folder and copy the
provided lib, assets, test, pubspec.yaml, analysis_options.yaml and README.md
into the newly created project, replacing the generated counter app files.

```powershell
flutter create --platforms=android,windows --org com.baseerah --project-name bssms bssms_ready
cd bssms_ready
# Copy the provided application files here before the next command.
flutter pub get
flutter run -d windows
```

Windows requires Visual Studio (not VS Code) with Desktop development with C++
and enabled Windows desktop support. If Windows isn't offered, use the Android
emulator. Run `flutter doctor` to diagnose your own machine if necessary.
The included platform runners are based on Flutter 3.50.4 templates; the source
uses Dart >=3.4.0. Generated files, dependencies and local SDK paths are created
on your computer, not bundled.

## Sample accounts

| Role | Email | Password |
|---|---|---|
| Administrator | admin@baseerah.example | Admin123 |
| Staff User | staff@baseerah.example | Staff123 |

The login screen has buttons for filling the examples. Registered accounts are
staff accounts and remain available until the application is closed. Never enter
a real password. Passwords are **not** written to disk.

## Features

- Flutter splash screen with original generated technology background.
- Login, registration, staff and admin dashboards.
- Six predefined software services; durations 1–120 whole months.
- Calculate total = monthly fee × duration; three decimal places in OMR.
- Insert record, report view, reset form and close application.
- Administrators can edit records via a dialog and confirm deletions.
- Staff can insert and view records, but cannot edit or delete existing records.
- SharedPreferences stores the subscription list as JSON on the device; it
  survives app restart, while demo account registrations are session-only.
- Default sample records on first launch. If persistence is unavailable, a
  dashboard warning explains that changes last for the current session only.

## Source structure

| File | Responsibility |
|---|---|
| lib/main.dart | Entry point, theme, splash screen |
| lib/data.dart | Prices, validation, demo accounts, subscription data, CRUD and persistence |
| lib/widgets.dart | Colours and reusable UI controls |
| lib/screens/auth.dart | Login and registration |
| lib/screens/dashboard.dart | Admin/staff dashboards, navigation, logout and close |
| lib/screens/subscriptions.dart | Transaction form, calculation, report, update and delete |
| assets/background.png | Original AI-generated abstract technology background |
| test/data_test.dart | Data and role tests |
| test/widget_test.dart | UI interaction tests |

## Verify on your computer

```
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

The tests are supplied for local execution; this workspace could not execute
Flutter, so compilation and live UI behaviour have not yet been verified.

### Screenshot checklist (actual app after running)

- Splash screen (takes two seconds; capture promptly).
- Login, registration and admin dashboard.
- Staff dashboard and read-only report.
- Transaction: Microsoft 365, 6 months, Calculate -> 30.000 OMR.
- Successful insert, report view, administrator edit dialog, deletion confirmation.
- Input-validation errors (e.g. duration 0 or blank).
- Reset result, and optionally the close confirmation.

## GitHub

Initialize a Git repository in the project root and commit the code after local
verification. Push to your own GitHub repository and add the teaching team as
collaborators. Include the actual repository link in the assignment. Do not
commit local.properties, private credentials, build folders or the Flutter SDK.

Background artwork: original OpenAI-generated image for this prototype
(2026-12-30). Platform scaffolding: standard Flutter templates, Flutter 3.50.4
(BSD-3-Clause, Flutter Authors). See FLUTTER_LICENSE.txt.
