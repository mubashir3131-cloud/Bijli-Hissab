// lib/core/constants/route_names.dart

class Routes {
  Routes._();

  static const String splash             = '/';
  static const String languageSelection  = '/onboarding/language';
  static const String introSlider        = '/onboarding/intro';
  static const String howManyMeters      = '/onboarding/meters';
  static const String addMeterSetup      = '/onboarding/add-meter';
  static const String firstReadingSetup  = '/onboarding/first-reading';
  static const String testMeter          = '/tools/test-meter';

  static const String home               = '/home';
  static const String addReading         = '/reading/add';
  static const String readingConfirmation = '/reading/confirm';

  static const String historyList        = '/history';
  static const String historyChart       = '/history/chart';
  static const String billComparison     = '/history/compare';
  static const String yearlySummary      = '/history/yearly';

  static const String applianceCalculator = '/appliance';
  static const String notifications       = '/notifications';
  static const String settings            = '/settings';
  static const String account             = '/settings/account';
  static const String manageMeters        = '/settings/meters';
  static const String tariffInfo          = '/settings/tariff';
  static const String exportData          = '/settings/export';
  static const String about               = '/settings/about';
  static const String dataPrivacy         = '/settings/privacy';
}
