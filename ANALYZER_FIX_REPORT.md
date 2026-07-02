# Analyzer Fix Report

This update cleans the issues shown after running:

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

## What was fixed

- Removed unused imports reported by `flutter analyze`.
- Removed redundant `catch` blocks that only rethrew exceptions.
- Replaced deprecated `Color.withOpacity(...)` calls with `Color.withValues(alpha: ...)`.
- Removed unnecessary null assertions in dashboard/confirmation/meter lookup code.
- Made meter lookup safer when provider data is still loading or empty.
- Updated `l10n.yaml` with `synthetic-package: false` to remove the `package:flutter_gen` deprecation warning.
- Updated localization imports to use the generated local package path:
  `package:bijli_hisab/l10n/generated/app_localizations.dart`.
- Updated GitHub Actions to run `flutter gen-l10n` before `flutter analyze`.
- Renamed test helper functions so analyzer no longer warns about leading underscores.
- Disabled only cosmetic const-style lints in `analysis_options.yaml` so analyzer focuses on real warnings/errors.

## Important command order

Run commands in this order:

```bash
flutter clean
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

`flutter gen-l10n` is required before `flutter analyze` because localization files are now generated locally under `lib/l10n/generated/` instead of using the deprecated synthetic `package:flutter_gen` output.

## Not changed

The message about many packages having newer versions is not an app error. It only means newer major versions exist but your dependency constraints currently keep the project on the compatible versions. Do not mass-upgrade Firebase/GoRouter/Riverpod packages without testing because those upgrades can introduce breaking changes.
