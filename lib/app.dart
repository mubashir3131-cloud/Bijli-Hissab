// lib/app.dart
// Root app widget: routing, theming, localization

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/providers.dart';
import 'theme/app_theme.dart';
import 'core/constants/route_names.dart';
import 'core/constants/app_constants.dart';

// ─── Screens ──────────────────────────────────────────────────────────────────
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/language_selection_screen.dart';
import 'screens/onboarding/intro_slider_screen.dart';
import 'screens/onboarding/how_many_meters_screen.dart';
import 'screens/onboarding/add_meter_screen.dart';
import 'screens/onboarding/first_reading_screen.dart';
import 'screens/home/home_dashboard_screen.dart';
import 'screens/reading/add_reading_screen.dart';
import 'screens/reading/reading_confirmation_screen.dart';
import 'screens/meter/meter_detail_screen.dart';
import 'screens/meter/bill_breakdown_screen.dart';
import 'screens/history/history_list_screen.dart';
import 'screens/history/history_chart_screen.dart';
import 'screens/history/bill_comparison_screen.dart';
import 'screens/history/yearly_summary_screen.dart';
import 'screens/appliance/appliance_calculator_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/settings/account_screen.dart';
import 'screens/settings/manage_meters_screen.dart';
import 'screens/settings/tariff_info_screen.dart';
import 'screens/settings/export_screen.dart';
import 'screens/settings/about_screen.dart';
import 'screens/settings/data_privacy_screen.dart';
import 'screens/tools/test_meter_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: Routes.splash,
  routes: [
    GoRoute(
      path: Routes.splash,
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: Routes.languageSelection,
      builder: (_, __) => const LanguageSelectionScreen(),
    ),
    GoRoute(
      path: Routes.introSlider,
      builder: (_, __) => const IntroSliderScreen(),
    ),
    GoRoute(
      path: Routes.howManyMeters,
      builder: (_, __) => const HowManyMetersScreen(),
    ),
    GoRoute(
      path: Routes.addMeterSetup,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return AddMeterScreen(isSetup: extra?['isSetup'] as bool? ?? true);
      },
    ),
    GoRoute(
      path: Routes.firstReadingSetup,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return FirstReadingScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.testMeter,
      builder: (_, __) => const TestMeterScreen(),
    ),
    GoRoute(
      path: Routes.home,
      builder: (_, __) => const HomeDashboardScreen(),
    ),
    GoRoute(
      path: Routes.addReading,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return AddReadingScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.readingConfirmation,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        if (extra == null) {
          return const HomeDashboardScreen();
        }
        return ReadingConfirmationScreen(
          meterId: extra['meterId'] as String,
          currentReading: extra['currentReading'] as double,
          previousReading: extra['previousReading'] as double?,
          readingDate: extra['readingDate'] as DateTime,
          isMeterReplacement: extra['isMeterReplacement'] as bool? ?? false,
        );
      },
    ),
    GoRoute(
      path: '/meter/:meterId',
      builder: (context, state) {
        return MeterDetailScreen(meterId: state.pathParameters['meterId']!);
      },
    ),
    GoRoute(
      path: '/meter/:meterId/bill',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return BillBreakdownScreen(
          meterId: state.pathParameters['meterId']!,
          billId: extra?['billId'] as String?,
        );
      },
    ),
    GoRoute(
      path: Routes.historyList,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return HistoryListScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.historyChart,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return HistoryChartScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.billComparison,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return BillComparisonScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.yearlySummary,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return YearlySummaryScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.applianceCalculator,
      builder: (context, state) {
        final meterId = state.extra as String? ?? '';
        return ApplianceCalculatorScreen(meterId: meterId);
      },
    ),
    GoRoute(
      path: Routes.notifications,
      builder: (_, __) => const NotificationsScreen(),
    ),
    GoRoute(
      path: Routes.settings,
      builder: (_, __) => const SettingsScreen(),
    ),
    GoRoute(
      path: Routes.account,
      builder: (_, __) => const AccountScreen(),
    ),
    GoRoute(
      path: Routes.manageMeters,
      builder: (_, __) => const ManageMetersScreen(),
    ),
    GoRoute(
      path: Routes.tariffInfo,
      builder: (_, __) => const TariffInfoScreen(),
    ),
    GoRoute(
      path: Routes.exportData,
      builder: (_, __) => const ExportScreen(),
    ),
    GoRoute(
      path: Routes.about,
      builder: (_, __) => const AboutScreen(),
    ),
    GoRoute(
      path: Routes.dataPrivacy,
      builder: (_, __) => const DataPrivacyScreen(),
    ),
  ],
);

class BijliHisabApp extends ConsumerWidget {
  const BijliHisabApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightThemeFor(locale),
      darkTheme: AppTheme.darkThemeFor(locale),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
