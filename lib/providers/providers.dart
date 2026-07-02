// lib/providers/providers.dart
// All Riverpod providers in one file for clarity

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../repositories/auth_repository.dart';
import '../repositories/meter_repository.dart';
import '../repositories/reading_repository.dart';
import '../repositories/bill_repository.dart';
import '../repositories/alert_repository.dart';
import '../repositories/tariff_repository.dart';
import '../models/meter_model.dart';
import '../models/reading_model.dart';
import '../models/bill_model.dart';
import '../models/alert_model.dart';
import '../models/tariff_slab_model.dart';
import '../logic/calculation_engine.dart';
import '../core/constants/app_constants.dart';

// ─── SharedPreferences ────────────────────────────────────────────────────────
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in ProviderScope'),
);

// ─── Repositories ─────────────────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final meterRepositoryProvider = Provider<MeterRepository>((ref) => MeterRepository());
final readingRepositoryProvider = Provider<ReadingRepository>((ref) => ReadingRepository());
final billRepositoryProvider = Provider<BillRepository>((ref) => BillRepository());
final alertRepositoryProvider = Provider<AlertRepository>((ref) => AlertRepository());
final tariffRepositoryProvider = Provider<TariffRepository>((ref) => TariffRepository());

// True when the app runs in local/demo mode without Firebase. This is used by
// Flutter Web fallback so the UI can be tested before Firebase web config is
// available.
final demoModeProvider = Provider<bool>((ref) => false);

// ─── Auth State ───────────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).value;
});

final isSignedInProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

final isAnonymousProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.isAnonymous ?? true;
});

// ─── Theme Provider ───────────────────────────────────────────────────────────
class ThemeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferences _prefs;

  ThemeNotifier(this._prefs)
      : super(_loadTheme(_prefs));

  static ThemeMode _loadTheme(SharedPreferences prefs) {
    final saved = prefs.getString(AppConstants.prefThemeMode);
    switch (saved) {
      case 'light': return ThemeMode.light;
      case 'dark':  return ThemeMode.dark;
      default:      return ThemeMode.system;
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await _prefs.setString(AppConstants.prefThemeMode, mode.name);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeNotifier(prefs);
});

// ─── Locale Provider ──────────────────────────────────────────────────────────
class LocaleNotifier extends StateNotifier<Locale> {
  final SharedPreferences _prefs;

  LocaleNotifier(this._prefs)
      : super(_loadLocale(_prefs));

  static Locale _loadLocale(SharedPreferences prefs) {
    final saved = prefs.getString(AppConstants.prefLocale) ?? 'en';
    return Locale(saved);
  }

  Future<void> setLocale(String languageCode) async {
    state = Locale(languageCode);
    await _prefs.setString(AppConstants.prefLocale, languageCode);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocaleNotifier(prefs);
});

// ─── Onboarding State ─────────────────────────────────────────────────────────
final onboardingDoneProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(AppConstants.prefOnboardingDone) ?? false;
});

// ─── Meters ───────────────────────────────────────────────────────────────────
final metersProvider = StreamProvider<List<MeterModel>>((ref) {
  final isDemoMode = ref.watch(demoModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isDemoMode && user == null) return const Stream.empty();
  return ref.watch(meterRepositoryProvider).watchMeters();
});

final selectedMeterIdProvider = StateProvider<String?>((ref) => null);

final selectedMeterProvider = Provider<MeterModel?>((ref) {
  final meters = ref.watch(metersProvider).value ?? [];
  final selectedId = ref.watch(selectedMeterIdProvider);
  if (meters.isEmpty) return null;
  if (selectedId == null) return meters.first;
  return meters.firstWhere(
    (m) => m.id == selectedId,
    orElse: () => meters.first,
  );
});

// ─── Readings ─────────────────────────────────────────────────────────────────
final readingsProvider = StreamProvider.family<List<ReadingModel>, String>((ref, meterId) {
  final isDemoMode = ref.watch(demoModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isDemoMode && user == null) return const Stream.empty();
  return ref.watch(readingRepositoryProvider).watchReadings(meterId);
});

final latestReadingProvider = FutureProvider.family<ReadingModel?, String>((ref, meterId) {
  final isDemoMode = ref.watch(demoModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isDemoMode && user == null) return null;
  return ref.watch(readingRepositoryProvider).getLatestReading(meterId);
});

// ─── Bills ────────────────────────────────────────────────────────────────────
final billsProvider = StreamProvider.family<List<BillModel>, String>((ref, meterId) {
  final isDemoMode = ref.watch(demoModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isDemoMode && user == null) return const Stream.empty();
  return ref.watch(billRepositoryProvider).watchBills(meterId);
});

// ─── Alerts ───────────────────────────────────────────────────────────────────
final alertsProvider = StreamProvider<List<AlertModel>>((ref) {
  final isDemoMode = ref.watch(demoModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isDemoMode && user == null) return const Stream.empty();
  return ref.watch(alertRepositoryProvider).watchAlerts();
});

final unreadAlertCountProvider = StreamProvider<int>((ref) {
  final isDemoMode = ref.watch(demoModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isDemoMode && user == null) return Stream.value(0);
  return ref.watch(alertRepositoryProvider).watchUnreadCount();
});

// ─── Tariff ───────────────────────────────────────────────────────────────────
final tariffConfigProvider = Provider.family<TariffConfig, (String, String)>((ref, args) {
  final disco = args.$1;
  final category = args.$2;
  return ref.watch(tariffRepositoryProvider).getTariffConfig(disco, category);
});

// ─── Dashboard State ──────────────────────────────────────────────────────────
// The main computed state that drives the Home Dashboard hero gauge
final dashboardStateProvider = Provider.family<DashboardState?, String>((ref, meterId) {
  final metersAsync = ref.watch(metersProvider);
  final meter = metersAsync.value?.firstWhere(
    (m) => m.id == meterId,
    orElse: () => throw StateError('Meter not found'),
  );
  if (meter == null) return null;

  final readingsAsync = ref.watch(readingsProvider(meterId));
  final readings = readingsAsync.value ?? [];
  if (readings.isEmpty) return null;

  // Latest reading has the cumulative units used since billing cycle start
  // We look at readings within the current billing cycle
  final now = DateTime.now();
  final cycleStart = _getCycleStart(meter.billingCycleStartDay, now);

  // Find the last reading before or at cycleStart (that's the "previous" reading)
  // and the latest reading in the cycle
  final sortedReadings = List<ReadingModel>.from(readings)
    ..sort((a, b) => a.readingDate.compareTo(b.readingDate));

  ReadingModel? cycleBaseReading;
  ReadingModel? latestReading;

  for (final r in sortedReadings) {
    if (r.readingDate.isBefore(cycleStart)) {
      cycleBaseReading = r;
    } else {
      latestReading = r;
    }
  }

  if (latestReading == null) return null;

  final baseValue = cycleBaseReading?.readingValue ?? latestReading.readingValue;
  final unitsUsedSoFar = (latestReading.readingValue - baseValue).clamp(0.0, double.infinity);

  final tariff = ref.watch(tariffConfigProvider((meter.disco, meter.tariffCategory)));

  return computeDashboardState(
    unitsUsedSoFar: unitsUsedSoFar,
    tariffCategory: meter.tariffCategory,
    slabs: tariff.slabs,
    fixedCharge: tariff.fixedCharge,
    cycleStart: cycleStart,
    today: now,
    totalCycleDays: AppConstants.defaultBillingCycleDays,
  );
});

// ─── Reading count (for sign-in prompt trigger) ───────────────────────────────
final totalReadingCountProvider = Provider<int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getInt(AppConstants.prefReadingCountForPrompt) ?? 0;
});

final showSignInPromptProvider = Provider<bool>((ref) {
  final isAnon = ref.watch(isAnonymousProvider);
  final count = ref.watch(totalReadingCountProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final alreadyShown = prefs.getBool(AppConstants.prefSignInPromptShown) ?? false;
  return isAnon && count >= AppConstants.signinPromptAfterReadings && !alreadyShown;
});

// ─── Helper ───────────────────────────────────────────────────────────────────
DateTime _getCycleStart(int startDay, DateTime now) {
  // If today >= startDay, cycle started this month
  if (now.day >= startDay) {
    return DateTime(now.year, now.month, startDay);
  }
  // Otherwise cycle started last month
  final lastMonth = DateTime(now.year, now.month - 1, 1);
  return DateTime(lastMonth.year, lastMonth.month, startDay);
}
