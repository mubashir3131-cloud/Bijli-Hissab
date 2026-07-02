# Bijli Hisab — Project Update Report

Updated on: 2026-06-30

## Completed changes

### 1. Real projection on reading confirmation

- Removed the hardcoded `bill.totalEstimatedBill * 1.5` projection.
- Added cycle-aware projection using `computeProjection()`.
- Reading confirmation now displays daily average and projected end-cycle bill from the same calculation engine used by the dashboard.

Files changed:

- `lib/screens/reading/reading_confirmation_screen.dart`
- `lib/logic/calculation_engine.dart`

### 2. CY-2026 tariff fallback update

- Updated default tariff fallback values to S.R.O No. 279(I)/2026 / CY-2026 residential rates.
- Added slab-specific fixed charge support because CY-2026 domestic fixed charges vary by usage slab.
- Updated `DefaultTariffs.rawJson` so the same structure can be pasted into Firebase Remote Config.

Files changed:

- `lib/models/tariff_slab_model.dart`
- `lib/logic/calculation_engine.dart`
- `lib/screens/settings/tariff_info_screen.dart`
- `REMOTE_CONFIG_SETUP.md`

Verification sources used:

- IESCO Tariff Guide — S.R.O No. 279(I)/2026, February 2026
- NEPRA TRF-100 XWDISCOs and KE Rationalization of Tariff decision dated 2026-02-11

Important launch note: these values are still fallbacks. Before launch, paste the JSON into Firebase Remote Config and verify against the target DISCO's latest official notification and a real bill sample.

### 3. Firestore security rules

- Added `firestore.rules` with per-user isolation under `/users/{uid}/**`.
- Added authenticated read/admin-write access for `/tariff_config/{discoId}` and `/appliances_catalog/{applianceId}`.
- Denied all other paths by default.
- Added `firebase.json` so Firebase CLI knows which rules file to deploy.
- Added deployment instructions.

Files added:

- `firestore.rules`
- `firebase.json`
- `FIRESTORE_SETUP.md`

### 4. Urdu typography hardening

- Added `google_fonts` dependency.
- Updated theme creation to switch globally between Inter and Noto Nastaliq Urdu based on locale.
- Removed hardcoded Inter from reusable text styles so theme-level locale font can apply.
- Updated Urdu-specific text styles to use Google Fonts.

Files changed/added:

- `pubspec.yaml`
- `lib/app.dart`
- `lib/theme/app_theme.dart`
- `lib/theme/app_text_styles.dart`
- `lib/screens/settings/settings_screen.dart`
- `FONT_SETUP.md`

Important note: font binaries are not included in this zip. Runtime Google Fonts support is implemented, and `FONT_SETUP.md` explains how to bundle Noto Nastaliq Urdu for offline production builds.

### 5. Dark-mode warning color fixed

- Changed `statusOrangeDark` from the exact accent color to a distinct warning orange.

File changed:

- `lib/theme/app_colors.dart`

### 6. GST/FPA/QTA tax-base documented

- Centralized and documented the V1 GST base assumption in `calculateBill()`.
- Current logic keeps FPA/QTA in the taxable base.
- Added a clear comment telling future maintainers where to adjust if a real bill sample proves a different treatment.

File changed:

- `lib/logic/calculation_engine.dart`

### 7. Export screen status

- Export remains Phase 2 and already shows a clear coming-soon state with disabled PDF/Excel actions.
- No silent/broken tap behavior remains for V1.

File reviewed:

- `lib/screens/settings/export_screen.dart`

### 8. Home dashboard no-internet state

- Replaced raw `Error: $e` on the home dashboard with a user-friendly error card.
- Connectivity-style Firestore errors now show a calm no-internet message and retry button.
- Added English and Urdu localization keys.

Files changed:

- `lib/screens/home/home_dashboard_screen.dart`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_ur.arb`

### 9. RTL QA checklist

- Added a manual Urdu/RTL QA checklist covering all 23 screens.

File added:

- `RTL_QA_CHECKLIST.md`

### 10. CI workflow

- Added GitHub Actions workflow for `flutter pub get`, `flutter analyze`, and `flutter test` on push/PR.

File added:

- `.github/workflows/flutter_tests.yml`

## Follow-up required outside code

1. Run `flutter pub get` because `google_fonts` was added.
2. Run `flutter gen-l10n` if your Flutter setup does not auto-generate localizations.
3. Run `flutter analyze` and `flutter test` locally or in GitHub Actions.
4. Deploy Firestore rules with `firebase deploy --only firestore:rules`.
5. Publish the tariff JSON into Firebase Remote Config.
6. Test Urdu mode manually on real devices using `RTL_QA_CHECKLIST.md`.
7. Compare GST/FPA/QTA output against a real current DISCO bill before public launch.
