// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // ── App identity ───────────────────────────────────────────────────────────
  static const String appName      = 'Bijli Hisab';
  static const String appNameUrdu  = 'بجلی حساب';
  static const String packageName  = 'com.bijlihisab.bijliHisab';

  // ── Firestore collections ──────────────────────────────────────────────────
  static const String usersCollection        = 'users';
  static const String metersCollection       = 'meters';
  static const String readingsCollection     = 'readings';
  static const String billsCollection        = 'bills';
  static const String alertsCollection       = 'alerts';
  static const String tariffConfigCollection = 'tariff_config';
  static const String settingsDoc            = 'settings';

  // ── Remote Config keys ────────────────────────────────────────────────────
  static const String rcKeyTariffDefault   = 'tariff_default';
  static const String rcKeyTariffLesco     = 'tariff_lesco';
  static const String rcKeyTariffMepco     = 'tariff_mepco';
  static const String rcKeyTariffFesco     = 'tariff_fesco';
  static const String rcKeyTariffGepco     = 'tariff_gepco';
  static const String rcKeyTariffIesco     = 'tariff_iesco';
  static const String rcKeyTariffPesco     = 'tariff_pesco';
  static const String rcKeyTariffHesco     = 'tariff_hesco';
  static const String rcKeyTariffQesco     = 'tariff_qesco';
  static const String rcKeyTariffSepco     = 'tariff_sepco';
  static const String rcKeyTariffTesco     = 'tariff_tesco';
  static const String rcKeyTariffKElectric = 'tariff_kelectric';

  // ── SharedPreferences keys ────────────────────────────────────────────────
  static const String prefOnboardingDone          = 'onboarding_done';
  static const String prefThemeMode               = 'theme_mode';
  static const String prefLocale                  = 'locale';
  static const String prefReadingCountForPrompt   = 'reading_count_for_prompt';
  static const String prefSignInPromptShown       = 'signin_prompt_shown';

  // ── Business logic constants ───────────────────────────────────────────────
  static const int    defaultBillingCycleDays   = 30;
  static const double defaultGstPercent         = 18.0;
  static const int    signinPromptAfterReadings = 5;

  // ── Meter types ───────────────────────────────────────────────────────────
  static const String meterTypeHome   = 'home';
  static const String meterTypeShop   = 'shop';
  static const String meterTypeOffice = 'office';
  static const String meterTypeCustom = 'custom';

  // ── Tariff categories ──────────────────────────────────────────────────────
  static const String categoryLifeline     = 'lifeline';
  static const String categoryProtected    = 'protected';
  static const String categoryNonProtected = 'non_protected';

  // ── DISCO list ────────────────────────────────────────────────────────────
  static const List<String> discoList = [
    'LESCO',      // Lahore Electric Supply Company
    'MEPCO',      // Multan Electric Power Company
    'FESCO',      // Faisalabad Electric Supply Company
    'GEPCO',      // Gujranwala Electric Power Company
    'IESCO',      // Islamabad Electric Supply Company
    'PESCO',      // Peshawar Electric Supply Company
    'HESCO',      // Hyderabad Electric Supply Company
    'QESCO',      // Quetta Electric Supply Company
    'SEPCO',      // Sukkur Electric Power Company
    'TESCO',      // Tribal Electric Supply Company
    'K-Electric', // Karachi Electric
  ];
}
