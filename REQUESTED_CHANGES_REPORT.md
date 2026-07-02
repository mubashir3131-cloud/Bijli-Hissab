# Bijli Hisab — Requested Changes Update

## Implemented

1. **Urdu display/font fallback improvement**
   - Removed emoji flag usage on the first language screen because CanvasKit/web fonts were showing square boxes.
   - Added EN/UR text badges.
   - Forced Flutter web to use browser/HTML rendering through `web/index.html`, so Urdu can use browser/system fonts instead of missing CanvasKit glyphs.
   - Added broader Urdu font fallback list: Noto Nastaliq Urdu, Noto Naskh Arabic, Jameel Noori Nastaleeq, Segoe UI, Tahoma, Arial.

2. **Language should actually change more onboarding UI**
   - Added a small localization helper.
   - Updated Language, Meter Count, Add Meter, First Reading, Add Reading photo dialog, and key Home advice UI to show Urdu text when Urdu is selected.

3. **Test Meter / Previous Bill Checker**
   - Added a new `Test Previous Bill` screen.
   - User can enter DISCO, category, previous reading, current reading, and paid bill amount.
   - The screen calculates units and estimated bill without saving anything to meters/readings/history.
   - Added entry buttons from Meter Count and Add Meter screens.

4. **Custom Meter Type**
   - When user taps `Custom`, the meter name field clears and focuses so the user can type their own meter name.

5. **Billing Cycle Start Day**
   - Kept plus/minus buttons.
   - Added manual editable field, so the user can type the day directly.
   - Value is clamped safely from 1 to 28.

6. **Photo Reading Button**
   - Added a photo/camera button near current reading on First Reading and Add Reading screens.
   - In this web build it opens a clear OCR-ready note. Android production should connect ML Kit OCR or another OCR service to auto-fill the reading from the image.

7. **Protected / Non-Protected Suggestions**
   - Added a `Protected Tips` button on the Home screen.
   - Added a live suggestion card.
   - If a protected user crosses around 150 units in the first 15 days, app warns and gives a daily units target.
   - Non-protected users get a recovery plan suggestion and are told to verify category rules from their DISCO bill.

8. **Multi-meter Remove Option**
   - Other meter cards now show a delete button.
   - Delete asks for confirmation and removes meter/readings in local demo mode.

9. **Appliance Calculator Improvements**
   - Added appliance quantity controls.
   - Monthly appliance cost now uses the same bill calculation engine/tariff config instead of a hardcoded Rs 35/unit estimate.

## Important limitation

The OCR auto-reading feature needs native OCR integration before production. The UI hook is in place, but web demo cannot reliably extract meter numbers from photos without adding an OCR service/plugin and platform configuration.

## Recommended local QA flow

Run:

```bash
flutter clean
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d chrome
```

Then test:

1. Language → Urdu should render readable text, not boxes.
2. Meter Count → Test Previous Bill should open and calculate without saving.
3. Meter Count → 1 Meter → Add Meter.
4. Add Meter → Custom should focus meter name.
5. Billing Cycle Day should work with +/- and manual typing.
6. First Reading → Photo button should show OCR note.
7. Save reading → Home.
8. Home → Protected Tips should show daily target.
9. Add second meter → other meter card should show delete button.
10. Appliance Calculator → quantity controls and tariff-based cost should update.
