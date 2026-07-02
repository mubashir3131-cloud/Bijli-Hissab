# Urdu Font Setup

This build does **not** fetch Google Fonts at runtime. That is intentional: runtime font downloads can fail on Flutter Web/offline networks and can produce a blank or broken first launch.

Current behavior:

- English uses the platform/browser default font stack.
- Urdu uses `fontFamilyFallback` with common Urdu/Arabic-capable fonts:
  `Noto Nastaliq Urdu`, `Noto Naskh Arabic`, `Arial`.
- No font binary is included in this generated zip.

For production, add a proper open-license Urdu Nastaliq font locally:

1. Download an open-license Noto Nastaliq Urdu font from the official Google Fonts source.
2. Put the `.ttf` file in `assets/fonts/`.
3. Add this to `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  generate: true
  assets:
    - assets/fonts/
  fonts:
    - family: NotoNastaliqUrdu
      fonts:
        - asset: assets/fonts/NotoNastaliqUrdu-Regular.ttf
```

4. In `lib/theme/app_theme.dart`, set Urdu `appFontFamily` to `NotoNastaliqUrdu`.

Do not rely on runtime font downloading for production if Urdu rendering must work on first launch and offline.
