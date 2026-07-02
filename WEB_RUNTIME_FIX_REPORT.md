# Bijli Hisab — Web Runtime / Blank Screen Fix Report

## Root cause found

The white page in Chrome was a runtime startup crash, not a normal UI issue.
The important bug was in `TariffRepository`:

```dart
TariffRepository({FirebaseRemoteConfig? remoteConfig, FirebaseFirestore? firestore})
  : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance,
    _firestore = firestore ?? FirebaseFirestore.instance;
```

The previous web fallback called `super(remoteConfig: null, firestore: null)`, but because the constructor used `??`, it still touched `FirebaseRemoteConfig.instance` and `FirebaseFirestore.instance` before Firebase was initialized. Since `firebase_options.dart` has no web config, Chrome could crash with a blank page.

## What changed

1. Added `TariffRepository.fallback()` that does not touch Firebase at all.
2. Updated `main.dart` so Flutter Web runs in local demo mode.
3. Added SharedPreferences-backed local repositories for meters, readings, bills, and alerts so the user flow can be tested in Chrome without Firebase.
4. Added `demoModeProvider` so providers do not block streams when there is no Firebase user in web demo mode.
5. Removed runtime Google Fonts fetching from the app. This prevents another common Flutter Web blank/offline startup issue. Urdu now uses platform/browser font fallback until a real bundled font is added.
6. Added a startup error screen so mobile/Firebase setup errors show a readable message instead of a blank app.
7. Fixed first-reading onboarding so the optional previous-bill reading is actually stored as the cycle baseline instead of being ignored.

## What should work now in Chrome

Run:

```bash
flutter clean
flutter pub get
flutter gen-l10n
flutter run -d chrome
```

Then test:

1. Splash screen appears.
2. Language selection opens.
3. Intro/onboarding flow opens.
4. Add meter works.
5. First reading works.
6. If previous reading is entered, dashboard shows actual units used so far.
7. Dashboard, history, bill estimate, add reading, settings, and tariff info can be opened in local demo mode.

## Production note

The Chrome/web mode in this zip is a local demo fallback because `firebase_options.dart` still contains placeholders and explicitly has no web Firebase config. For production Firebase sync/auth, run:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Select Android/iOS/Web as needed, then enable Firebase Auth, Firestore, and Remote Config in Firebase Console.
