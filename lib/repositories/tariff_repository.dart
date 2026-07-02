// lib/repositories/tariff_repository.dart
// Fetches tariff slabs from Firebase Remote Config (primary)
// with Firestore as secondary and DefaultTariffs as offline fallback.

import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tariff_slab_model.dart';
import '../core/constants/app_constants.dart';

class TariffRepository {
  final FirebaseRemoteConfig? _remoteConfig;
  final FirebaseFirestore? _firestore;

  TariffRepository({
    FirebaseRemoteConfig? remoteConfig,
    FirebaseFirestore? firestore,
  })  : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Fallback-only repository for Flutter Web/dev mode when Firebase has not
  /// been configured yet. This constructor intentionally does NOT touch
  /// FirebaseRemoteConfig.instance or FirebaseFirestore.instance, because doing
  /// that before Firebase.initializeApp() causes the web app to crash with a
  /// blank white page.
  TariffRepository.fallback()
      : _remoteConfig = null,
        _firestore = null;

  /// Initialise Remote Config with reasonable fetch intervals.
  Future<void> initialize() async {
    final remoteConfig = _remoteConfig;
    if (remoteConfig == null) return;

    try {
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 12),
      ));

      // Set default values so the app works even before first fetch.
      await remoteConfig.setDefaults({
        AppConstants.rcKeyTariffDefault: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffLesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffMepco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffFesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffGepco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffIesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffPesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffHesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffQesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffSepco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffTesco: jsonEncode(DefaultTariffs.rawJson),
        AppConstants.rcKeyTariffKElectric: jsonEncode(DefaultTariffs.rawJson),
      });

      await remoteConfig.fetchAndActivate();
    } catch (_) {
      // Non-fatal: app works with defaults.
    }
  }

  /// Get tariff config for a specific DISCO and category from Remote Config.
  TariffConfig getTariffConfig(String disco, String category) {
    final remoteConfig = _remoteConfig;
    if (remoteConfig == null) return DefaultTariffs.getDefault(disco, category);

    try {
      final key = _remoteConfigKeyForDisco(disco);
      final jsonStr = remoteConfig.getString(key);
      if (jsonStr.isEmpty) return DefaultTariffs.getDefault(disco, category);

      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final cats = json['categories'] as Map<String, dynamic>?;
      if (cats == null) return DefaultTariffs.getDefault(disco, category);

      final catData = cats[category] as Map<String, dynamic>?;
      if (catData == null) return DefaultTariffs.getDefault(disco, category);

      return TariffConfig.fromMap(
        {
          'slabs': catData['slabs'],
          'fixed_charge': catData['fixed_charge'],
          'version': json['version'],
          'effective_date': json['effective_date'],
        },
        discoId: disco,
        category: category,
      );
    } catch (_) {
      return DefaultTariffs.getDefault(disco, category);
    }
  }

  /// Stream from Firestore tariff_config collection (fallback/override).
  Stream<TariffConfig?> watchFirestoreTariff(String disco, String category) {
    final firestore = _firestore;
    if (firestore == null) return const Stream<TariffConfig?>.empty();

    return firestore
        .collection(AppConstants.tariffConfigCollection)
        .doc(disco.toLowerCase())
        .snapshots()
        .map((snap) {
      if (!snap.exists) return null;
      final data = snap.data()!;
      final cats = data['categories'] as Map<String, dynamic>?;
      if (cats == null) return null;
      final catData = cats[category] as Map<String, dynamic>?;
      if (catData == null) return null;
      return TariffConfig.fromMap(
        {'slabs': catData['slabs'], 'fixed_charge': catData['fixed_charge']},
        discoId: disco,
        category: category,
      );
    });
  }

  /// Force refresh Remote Config (call when user manually refreshes).
  Future<void> refresh() async {
    final remoteConfig = _remoteConfig;
    if (remoteConfig == null) return;

    try {
      await remoteConfig.fetchAndActivate();
    } catch (_) {}
  }

  String _remoteConfigKeyForDisco(String disco) {
    switch (disco.toUpperCase()) {
      case 'LESCO':
        return AppConstants.rcKeyTariffLesco;
      case 'MEPCO':
        return AppConstants.rcKeyTariffMepco;
      case 'FESCO':
        return AppConstants.rcKeyTariffFesco;
      case 'GEPCO':
        return AppConstants.rcKeyTariffGepco;
      case 'IESCO':
        return AppConstants.rcKeyTariffIesco;
      case 'PESCO':
        return AppConstants.rcKeyTariffPesco;
      case 'HESCO':
        return AppConstants.rcKeyTariffHesco;
      case 'QESCO':
        return AppConstants.rcKeyTariffQesco;
      case 'SEPCO':
        return AppConstants.rcKeyTariffSepco;
      case 'TESCO':
        return AppConstants.rcKeyTariffTesco;
      case 'K-ELECTRIC':
        return AppConstants.rcKeyTariffKElectric;
      default:
        return AppConstants.rcKeyTariffDefault;
    }
  }
}
