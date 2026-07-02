# Firebase Remote Config Setup — Tariffs

Bijli Hisab reads tariff JSON from Firebase Remote Config first, then falls back to Firestore, then to Dart defaults.

## Required keys

Create these Remote Config parameters as **String** values:

- `tariff_default`
- `tariff_lesco`
- `tariff_mepco`
- `tariff_fesco`
- `tariff_gepco`
- `tariff_iesco`
- `tariff_pesco`
- `tariff_hesco`
- `tariff_qesco`
- `tariff_sepco`
- `tariff_tesco`
- `tariff_kelectric`

## JSON shape

Use the same structure as `DefaultTariffs.rawJson` in `lib/models/tariff_slab_model.dart`.

Important: CY-2026 residential fixed charges are slab-specific, so each slab can include `fixed_charge`.

```json
{
  "version": "SRO-279-I-2026",
  "effective_date": "2026-02-12",
  "source": "IESCO Tariff Guide S.R.O No. 279(I)/2026 + NEPRA TRF-100 decision dated 2026-02-11",
  "categories": {
    "lifeline": {
      "fixed_charge": 0,
      "slabs": [
        { "min_units": 1, "max_units": 50, "rate_per_unit": 3.95, "is_protected": true, "fixed_charge": 0 },
        { "min_units": 51, "max_units": 100, "rate_per_unit": 7.74, "is_protected": true, "fixed_charge": 0 }
      ]
    },
    "protected": {
      "fixed_charge": 0,
      "slabs": [
        { "min_units": 1, "max_units": 100, "rate_per_unit": 10.54, "is_protected": true, "fixed_charge": 200 },
        { "min_units": 101, "max_units": 200, "rate_per_unit": 13.01, "is_protected": true, "fixed_charge": 300 }
      ]
    },
    "non_protected": {
      "fixed_charge": 0,
      "slabs": [
        { "min_units": 1, "max_units": 100, "rate_per_unit": 22.44, "fixed_charge": 275 },
        { "min_units": 101, "max_units": 200, "rate_per_unit": 28.91, "fixed_charge": 300 },
        { "min_units": 201, "max_units": 300, "rate_per_unit": 33.10, "fixed_charge": 350 },
        { "min_units": 301, "max_units": 400, "rate_per_unit": 36.46, "fixed_charge": 400 },
        { "min_units": 401, "max_units": 500, "rate_per_unit": 38.95, "fixed_charge": 500 },
        { "min_units": 501, "max_units": 600, "rate_per_unit": 40.22, "fixed_charge": 675 },
        { "min_units": 601, "max_units": 700, "rate_per_unit": 41.85, "fixed_charge": 675 },
        { "min_units": 701, "max_units": 999999, "rate_per_unit": 47.20, "fixed_charge": 675 }
      ]
    }
  }
}
```

## Publish process

1. Firebase Console → Remote Config.
2. Add/update every key listed above.
3. Paste valid minified or formatted JSON as a string value.
4. Click **Publish changes**.
5. In app testing, call tariff refresh or restart the app after the Remote Config fetch interval.

## Launch warning

Before release, compare these values against the user’s target DISCO bill/notification because FCA/FPA, QTA, electricity duty, and surcharges may change monthly or quarterly.
