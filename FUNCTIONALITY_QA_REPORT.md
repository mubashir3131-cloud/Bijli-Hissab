# Bijli Hisab - Functionality QA / Web Onboarding Fix

## Fixed in this package

### 1. Language screen overflow and navigation
The language selection screen was overflowing at the bottom on Chrome/Web and the Continue button was partly hidden. This made the first onboarding step look broken and made it hard to proceed.

Changes:
- Moved the Continue button into a fixed `bottomNavigationBar` with `SafeArea`.
- Made the content scrollable and width-limited for desktop Chrome.
- Added direct navigation when the user taps English or Urdu, so selecting a language proceeds to the intro screen immediately.
- Kept the Continue button available as a fallback.

### 2. Meter count screen overflow prevention
The meter count screen now uses the same responsive pattern:
- Fixed bottom Continue button.
- Scrollable body.
- Desktop max-width layout.

## QA flow to test after extracting
Run:

```bash
flutter clean
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d chrome
```

Then verify:
1. Splash opens.
2. Language screen opens.
3. Tapping English or Urdu moves to intro screen.
4. Intro Next/Get Started moves forward.
5. Meter count screen selection + Continue moves to Add Meter.
6. Add Meter saves and moves to First Reading.
7. First Reading saves and moves to Home Dashboard.
8. Dashboard lets you add another reading.
9. History/Bill/Appliance/Settings screens open from dashboard.

## Notes
- Chrome/Web runs in local demo mode until Firebase Web configuration is added.
- Android/iOS production mode still expects Firebase configuration.
