# Manual RTL QA Checklist — Urdu Mode

Run this before public launch after `flutter pub get`.

## Setup

1. Launch the app on a real Android device and at least one small-screen emulator.
2. Go to Settings → Language → Urdu.
3. Restart the app once to confirm persisted locale/theme behavior.

## Screens to inspect

- Splash
- Language selection
- Intro slider
- How many meters
- Add meter
- First reading
- Home dashboard
- Add reading
- Reading confirmation
- Meter detail
- Bill breakdown
- History list
- History chart
- Bill comparison
- Yearly summary
- Appliance calculator
- Notifications
- Settings
- Account
- Manage meters
- Tariff info
- Export data
- About
- Data privacy

## What to check

- Text direction is RTL where Urdu is active.
- Icons beside text are visually sensible in RTL.
- Long Nastaliq labels do not clip vertically.
- Cards, buttons, chips, and gauges do not overflow on small screens.
- Numbers and currency remain readable.
- Urdu font renders as Nastaliq and not as a poor default fallback.

## Known implementation note

The current zip uses the `google_fonts` package for Noto Nastaliq Urdu instead of bundling a font file. See `FONT_SETUP.md` for offline bundled-font setup before production release.
