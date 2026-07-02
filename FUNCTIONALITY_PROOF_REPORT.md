# Bijli Hisab — Functional Proof Check

This build was re-checked for the full local Chrome onboarding flow after the previous UI/navigation issue.

## Fixed root cause

The app was creating a new `GoRouter` inside `BijliHisabApp.build()`. When the language changed, Riverpod rebuilt `MaterialApp`, a fresh router was created, and navigation after language selection could fail/reset. The router is now a persistent top-level `appRouter`.

## Updated onboarding flow

1. Splash screen opens.
2. If onboarding is not complete, it goes to language selection.
3. Tapping English or Urdu saves the locale and goes directly to meter setup flow.
4. Meter count screen opens.
5. Tapping `1 Meter`, `2 Meters`, or `3 or More` continues to add-meter setup.
6. Add Meter has a default `Home Meter` name so the user can quickly continue during testing.
7. Saving the meter goes to first-reading setup.
8. Saving first reading marks onboarding complete and goes to Home Dashboard.
9. Home Dashboard shows the meter and allows adding future readings.

## Static checks performed in this environment

Flutter CLI is not installed in this environment, so I could not execute `flutter analyze`, `flutter test`, or run Chrome here. I did a direct source-level check of the affected route/navigation files:

- `lib/app.dart`
- `lib/screens/splash/splash_screen.dart`
- `lib/screens/onboarding/language_selection_screen.dart`
- `lib/screens/onboarding/how_many_meters_screen.dart`
- `lib/screens/onboarding/add_meter_screen.dart`
- `lib/screens/onboarding/first_reading_screen.dart`
- `lib/repositories/local/local_data_repository.dart`

## Commands to run locally

```bash
flutter clean
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d chrome
```

## Expected manual test path

Use a fresh browser state or clear site data for localhost, then test:

Splash → Language → Meter Count → Add Meter → First Reading → Home Dashboard → Add Reading → Reading Confirmation → Save → Home Dashboard.
