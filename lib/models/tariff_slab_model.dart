// lib/models/tariff_slab_model.dart

class TariffSlab {
  final int minUnits;
  final int maxUnits;   // Use 999999 for "unlimited/open-ended"
  final double ratePerUnit;
  final bool isProtected;

  /// Optional monthly fixed charge for this usage slab.
  ///
  /// CY-2026 domestic tariffs introduced slab-level fixed charges for most
  /// residential categories, so this must live on the slab instead of only on
  /// TariffConfig. Old Remote Config payloads without this key still work.
  final double? fixedCharge;

  const TariffSlab({
    required this.minUnits,
    required this.maxUnits,
    required this.ratePerUnit,
    this.isProtected = false,
    this.fixedCharge,
  });

  factory TariffSlab.fromMap(Map<String, dynamic> m) => TariffSlab(
    minUnits: m['min_units'] as int? ?? 1,
    maxUnits: m['max_units'] as int? ?? 999999,
    ratePerUnit: (m['rate_per_unit'] as num?)?.toDouble() ?? 0,
    isProtected: m['is_protected'] as bool? ?? false,
    fixedCharge: (m['fixed_charge'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'min_units': minUnits,
    'max_units': maxUnits,
    'rate_per_unit': ratePerUnit,
    'is_protected': isProtected,
    if (fixedCharge != null) 'fixed_charge': fixedCharge,
  };

  @override
  String toString() =>
      'TariffSlab($minUnits–$maxUnits @ Rs $ratePerUnit, fixed: ${fixedCharge ?? 'config'})';
}

class TariffConfig {
  final List<TariffSlab> slabs;
  final double fixedCharge;
  final String discoId;
  final String category;
  final String? version;
  final String? effectiveDate;

  const TariffConfig({
    required this.slabs,
    required this.fixedCharge,
    required this.discoId,
    required this.category,
    this.version,
    this.effectiveDate,
  });

  factory TariffConfig.fromMap(
    Map<String, dynamic> m, {
    required String discoId,
    required String category,
  }) {
    final rawSlabs = (m['slabs'] as List<dynamic>?) ?? [];
    return TariffConfig(
      slabs: rawSlabs
          .map((s) => TariffSlab.fromMap(Map<String, dynamic>.from(s as Map)))
          .toList(),
      fixedCharge: (m['fixed_charge'] as num?)?.toDouble() ?? 0,
      discoId: discoId,
      category: category,
      version: m['version'] as String?,
      effectiveDate: m['effective_date'] as String?,
    );
  }
}

// ── Default Tariff Data ────────────────────────────────────────────────────────
// Source verified 2026-06-30:
// - IESCO Tariff Guide, S.R.O No. 279(I)/2026, February 2026, A-1 Residential.
// - NEPRA decision TRF-100 XWDISCOs and KE Rationalization of Tariff, 11-02-2026.
//
// These are fail-safe app defaults only. Production must still use Firebase
// Remote Config so tariff changes, FPA/FCA, QTA, ED, surcharges, and DISCO-specific
// notifications can be updated without an app release.
// TODO(tariff): Re-verify against official NEPRA/DISCO notifications before public launch
// and then at least monthly because FCA/FPA and QTA can change frequently.
class DefaultTariffs {
  DefaultTariffs._();

  static TariffConfig getDefault(String disco, String category) {
    switch (category.toLowerCase()) {
      case 'lifeline':     return _lifelineConfig(disco);
      case 'non_protected': return _nonProtectedConfig(disco);
      default:              return _protectedConfig(disco);
    }
  }

  static TariffConfig _lifelineConfig(String disco) => TariffConfig(
    discoId: disco,
    category: 'lifeline',
    fixedCharge: 0,
    version: 'SRO-279-I-2026',
    effectiveDate: '2026-02-12',
    slabs: const [
      TariffSlab(minUnits: 1,  maxUnits: 50,  ratePerUnit: 3.95, isProtected: true, fixedCharge: 0),
      TariffSlab(minUnits: 51, maxUnits: 100, ratePerUnit: 7.74, isProtected: true, fixedCharge: 0),
    ],
  );

  static TariffConfig _protectedConfig(String disco) => TariffConfig(
    discoId: disco,
    category: 'protected',
    fixedCharge: 0,
    version: 'SRO-279-I-2026',
    effectiveDate: '2026-02-12',
    slabs: const [
      TariffSlab(minUnits: 1,   maxUnits: 100, ratePerUnit: 10.54, isProtected: true, fixedCharge: 200),
      TariffSlab(minUnits: 101, maxUnits: 200, ratePerUnit: 13.01, isProtected: true, fixedCharge: 300),
    ],
  );

  static TariffConfig _nonProtectedConfig(String disco) => TariffConfig(
    discoId: disco,
    category: 'non_protected',
    fixedCharge: 0,
    version: 'SRO-279-I-2026',
    effectiveDate: '2026-02-12',
    slabs: const [
      TariffSlab(minUnits: 1,   maxUnits: 100,    ratePerUnit: 22.44, fixedCharge: 275),
      TariffSlab(minUnits: 101, maxUnits: 200,    ratePerUnit: 28.91, fixedCharge: 300),
      TariffSlab(minUnits: 201, maxUnits: 300,    ratePerUnit: 33.10, fixedCharge: 350),
      TariffSlab(minUnits: 301, maxUnits: 400,    ratePerUnit: 36.46, fixedCharge: 400),
      TariffSlab(minUnits: 401, maxUnits: 500,    ratePerUnit: 38.95, fixedCharge: 500),
      TariffSlab(minUnits: 501, maxUnits: 600,    ratePerUnit: 40.22, fixedCharge: 675),
      TariffSlab(minUnits: 601, maxUnits: 700,    ratePerUnit: 41.85, fixedCharge: 675),
      TariffSlab(minUnits: 701, maxUnits: 999999, ratePerUnit: 47.20, fixedCharge: 675),
    ],
  );

  // Raw JSON for Firebase Remote Config defaults. Keep this shape identical to
  // what is pasted into keys such as tariff_lesco, tariff_mepco, tariff_iesco.
  static const Map<String, dynamic> rawJson = {
    'version': 'SRO-279-I-2026',
    'effective_date': '2026-02-12',
    'source': 'IESCO Tariff Guide S.R.O No. 279(I)/2026 + NEPRA TRF-100 decision dated 2026-02-11',
    'categories': {
      'lifeline': {
        'fixed_charge': 0,
        'slabs': [
          {'min_units': 1,  'max_units': 50,  'rate_per_unit': 3.95, 'is_protected': true, 'fixed_charge': 0},
          {'min_units': 51, 'max_units': 100, 'rate_per_unit': 7.74, 'is_protected': true, 'fixed_charge': 0},
        ],
      },
      'protected': {
        'fixed_charge': 0,
        'slabs': [
          {'min_units': 1,   'max_units': 100, 'rate_per_unit': 10.54, 'is_protected': true, 'fixed_charge': 200},
          {'min_units': 101, 'max_units': 200, 'rate_per_unit': 13.01, 'is_protected': true, 'fixed_charge': 300},
        ],
      },
      'non_protected': {
        'fixed_charge': 0,
        'slabs': [
          {'min_units': 1,   'max_units': 100,    'rate_per_unit': 22.44, 'fixed_charge': 275},
          {'min_units': 101, 'max_units': 200,    'rate_per_unit': 28.91, 'fixed_charge': 300},
          {'min_units': 201, 'max_units': 300,    'rate_per_unit': 33.10, 'fixed_charge': 350},
          {'min_units': 301, 'max_units': 400,    'rate_per_unit': 36.46, 'fixed_charge': 400},
          {'min_units': 401, 'max_units': 500,    'rate_per_unit': 38.95, 'fixed_charge': 500},
          {'min_units': 501, 'max_units': 600,    'rate_per_unit': 40.22, 'fixed_charge': 675},
          {'min_units': 601, 'max_units': 700,    'rate_per_unit': 41.85, 'fixed_charge': 675},
          {'min_units': 701, 'max_units': 999999, 'rate_per_unit': 47.20, 'fixed_charge': 675},
        ],
      },
    },
  };
}
