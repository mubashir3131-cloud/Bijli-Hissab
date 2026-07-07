// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Bijli Hisab';

  @override
  String get appTagline => 'Understand your bill, ahead of time.';

  @override
  String get langEnglish => 'English';

  @override
  String get langUrdu => 'اردو';

  @override
  String get btnContinue => 'Continue';

  @override
  String get btnSave => 'Save';

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnEdit => 'Edit';

  @override
  String get btnDelete => 'Delete';

  @override
  String get btnDone => 'Done';

  @override
  String get btnSkip => 'Skip';

  @override
  String get btnNext => 'Next';

  @override
  String get btnAddMeter => 'Add Meter';

  @override
  String get btnAddReading => 'Add Reading';

  @override
  String get btnSignIn => 'Sign In';

  @override
  String get btnCreateAccount => 'Create Account';

  @override
  String get btnSignOut => 'Sign Out';

  @override
  String get btnLinkAccount => 'Save Your Data';

  @override
  String get splashLoading => 'Loading...';

  @override
  String get langSelectTitle => 'Choose Language';

  @override
  String get langSelectSubtitle => 'You can change this anytime in Settings';

  @override
  String get introTitle1 => 'Know Your Bill Before It Arrives';

  @override
  String get introSubtitle1 =>
      'Enter your meter reading and see your estimated bill instantly.';

  @override
  String get introTitle2 => 'Stay in the Protected Zone';

  @override
  String get introSubtitle2 =>
      'See exactly how many units you have left before your tariff increases.';

  @override
  String get introTitle3 => 'Track Every Month';

  @override
  String get introSubtitle3 =>
      'View your usage history and spot trends before they cost you.';

  @override
  String get setupMetersTitle => 'How many meters do you have?';

  @override
  String get setupMetersSubtitle => 'You can add more later.';

  @override
  String get meter1 => '1 Meter';

  @override
  String get meter2 => '2 Meters';

  @override
  String get meter3Plus => '3 or More';

  @override
  String get addMeterTitle => 'Set Up Your Meter';

  @override
  String get meterName => 'Meter Name';

  @override
  String get meterNameHint => 'e.g. Home, Shop, Office';

  @override
  String get meterType => 'Meter Type';

  @override
  String get meterTypeHome => 'Home';

  @override
  String get meterTypeShop => 'Shop';

  @override
  String get meterTypeOffice => 'Office';

  @override
  String get meterTypeCustom => 'Custom';

  @override
  String get selectDisco => 'Select Your DISCO';

  @override
  String get discoHint => 'Your electricity distribution company';

  @override
  String get selectCategory => 'Consumer Category';

  @override
  String get categoryLifeline => 'Lifeline (up to 100 units)';

  @override
  String get categoryProtected => 'Protected (up to 200 units)';

  @override
  String get categoryNonProtected => 'Non-Protected (above 200 units)';

  @override
  String get categoryHelp =>
      'Not sure? Most households in cities are Protected.';

  @override
  String get billingCycleDay => 'Billing Cycle Start Day';

  @override
  String get billingCycleDayHint =>
      'Day of month your cycle starts (e.g. 1, 5, 15)';

  @override
  String get firstReadingTitle => 'Enter Your Current Reading';

  @override
  String get firstReadingSubtitle =>
      'This is the number shown on your physical meter right now.';

  @override
  String get currentReading => 'Current Reading';

  @override
  String get previousReading => 'Previous Reading';

  @override
  String get readingDate => 'Reading Date';

  @override
  String get readingUnit => 'kWh (units)';

  @override
  String get readingHint => 'Enter meter reading';

  @override
  String get previousReadingHelp =>
      'From your last bill or last month\'s reading';

  @override
  String get homeTitle => 'Bijli Hisab';

  @override
  String homeGreeting(String time) {
    return 'Good $time';
  }

  @override
  String cycleProgress(int elapsed, int total) {
    return 'Day $elapsed of $total in this cycle';
  }

  @override
  String daysRemaining(int days) {
    return '$days days remaining';
  }

  @override
  String get noReadingYet => 'No reading entered yet for this cycle';

  @override
  String get addFirstReading => 'Tap to add your first reading';

  @override
  String unitsUsedSoFar(String units) {
    return '$units units used so far';
  }

  @override
  String costSoFar(String amount) {
    return '≈ $amount so far';
  }

  @override
  String remainingProtected(String units, String tier) {
    return '$units units left to stay $tier';
  }

  @override
  String crossedTier(String tier) {
    return 'You are now $tier for this cycle';
  }

  @override
  String projectionLine(String rate, String units) {
    return 'At $rate units/day → projected $units units by cycle-end';
  }

  @override
  String projectedBill(String amount) {
    return 'Projected bill: ≈ $amount';
  }

  @override
  String get disclaimer =>
      'This is an estimate. Your actual bill may differ due to FPA, taxes & DISCO charges.';

  @override
  String get disclaimerUrdu =>
      'Yeh andaza hai. Asal bill FPA, taxes, aur DISCO charges ki wajah se mukhtalif ho sakta hai.';

  @override
  String get statusGreen => 'On Track';

  @override
  String get statusOrange => 'Approaching Limit';

  @override
  String get statusRed => 'Limit Exceeded';

  @override
  String get tierLifeline => 'Lifeline';

  @override
  String get tierProtected => 'Protected';

  @override
  String get tierNonProtected => 'Non-Protected';

  @override
  String get addReadingTitle => 'Add New Reading';

  @override
  String get addReadingSubtitle => 'Enter the reading shown on your meter';

  @override
  String previousReadingLabel(String value, String date) {
    return 'Previous: $value units on $date';
  }

  @override
  String get rolloverTitle => 'Meter Replaced or Rolled Over?';

  @override
  String rolloverMessage(String current, String previous) {
    return 'Your new reading ($current) is lower than the previous reading ($previous). Has the meter been replaced, or did it roll over from 9999?';
  }

  @override
  String get rolloverConfirm => 'Yes, meter was replaced';

  @override
  String get rolloverCancel => 'Go back and correct';

  @override
  String get confirmTitle => 'Reading Confirmed';

  @override
  String unitsConsumed(String units) {
    return '$units units consumed';
  }

  @override
  String liveCost(String amount) {
    return '≈ $amount this cycle so far';
  }

  @override
  String get meterDetailTitle => 'Meter Details';

  @override
  String get cycleStats => 'This Cycle';

  @override
  String get historySection => 'Past Readings';

  @override
  String get billBreakdownTitle => 'Bill Breakdown';

  @override
  String get energyCharge => 'Energy Charge';

  @override
  String get fixedCharge => 'Fixed Monthly Charge';

  @override
  String get fpaCharge => 'Fuel Price Adjustment (FPA)';

  @override
  String get qtaCharge => 'Quarterly Tariff Adjustment (QTA)';

  @override
  String gstCharge(String percent) {
    return 'GST ($percent%)';
  }

  @override
  String get totalBill => 'Estimated Total';

  @override
  String slabLabel(int min, int max) {
    return 'Slab $min–$max units';
  }

  @override
  String ratePerUnit(String rate) {
    return '@ Rs $rate/unit';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get chartTitle => 'Usage Chart';

  @override
  String get last6Months => '6 Months';

  @override
  String get last12Months => '12 Months';

  @override
  String get comparisonTitle => 'Bill Comparison';

  @override
  String get thisMonth => 'This Month';

  @override
  String get lastMonth => 'Last Month';

  @override
  String get sameMonthLastYear => 'Same Month Last Year';

  @override
  String get yearlyTitle => 'Yearly Summary';

  @override
  String get totalUnits => 'Total Units';

  @override
  String get totalSpend => 'Total Spend';

  @override
  String get avgMonthly => 'Monthly Average';

  @override
  String get applianceTitle => 'Appliance Calculator';

  @override
  String get applianceName => 'Appliance';

  @override
  String get applianceWattage => 'Wattage (W)';

  @override
  String get applianceDailyHours => 'Daily Usage (hours)';

  @override
  String get applianceMonthlyUnits => 'Monthly Units';

  @override
  String get applianceMonthlyCost => 'Monthly Cost';

  @override
  String get addAppliance => 'Add Appliance';

  @override
  String get notificationsTitle => 'Alerts';

  @override
  String get noNotifications => 'No alerts yet';

  @override
  String get markAllRead => 'Mark All Read';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System Default';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsOn => 'Enabled';

  @override
  String get settingsNotificationsOff => 'Disabled';

  @override
  String get settingsDisco => 'My DISCO';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsManageMeters => 'Manage Meters';

  @override
  String get settingsTariffInfo => 'Tariff Information';

  @override
  String get settingsExport => 'Export Data';

  @override
  String get settingsAbout => 'About & Help';

  @override
  String get settingsPrivacy => 'Data & Privacy';

  @override
  String get accountTitle => 'Your Account';

  @override
  String get accountGuest => 'Guest Account';

  @override
  String get accountGuestDesc =>
      'Your data is saved to this device session. Sign in to protect it across reinstalls and devices.';

  @override
  String get accountLinked => 'Account Linked';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountGoogle => 'Continue with Google';

  @override
  String get accountEmailSignIn => 'Sign In with Email';

  @override
  String get accountWhySignIn => 'Why sign in?';

  @override
  String get accountWhySignInDesc =>
      'Signing in links your meter history to a permanent account. If you reinstall the app or switch phones, your data stays safe.';

  @override
  String get accountLinkSuccess => 'Account saved! Your data is now protected.';

  @override
  String get manageMetersTitle => 'Manage Meters';

  @override
  String get archiveMeter => 'Archive Meter';

  @override
  String get archivedMeters => 'Archived Meters';

  @override
  String get restoreMeter => 'Restore';

  @override
  String get deleteMeterPermanent => 'Delete Permanently';

  @override
  String get deleteMeterWarning =>
      'This will permanently delete this meter and all its history. This cannot be undone.';

  @override
  String get tariffInfoTitle => 'Understanding Your Electricity Bill';

  @override
  String get tariffInfoLifelineTitle => 'Lifeline Category';

  @override
  String get tariffInfoLifelineDesc =>
      'Consumers using up to 100 units per month qualify for the lowest subsidised rate. This is the Lifeline category.';

  @override
  String get tariffInfoProtectedTitle => 'Protected Category';

  @override
  String get tariffInfoProtectedDesc =>
      'Consumers using up to 200 units per month get protected (subsidised) rates. Once you cross 200 units, your entire bill switches to Non-Protected rates.';

  @override
  String get tariffInfoNonProtTitle => 'Non-Protected Category';

  @override
  String get tariffInfoNonProtDesc =>
      'Consumers using over 200 units per month pay the full commercial rate — which is significantly higher. Each additional slab of 100 units has a progressively higher rate.';

  @override
  String get tariffInfoFpaTitle => 'Fuel Price Adjustment (FPA)';

  @override
  String get tariffInfoFpaDesc =>
      'Added monthly by your DISCO based on the cost of fuel used to generate electricity. It can be positive (adding to your bill) or negative (reducing it). Announced monthly.';

  @override
  String get tariffInfoQtaTitle => 'Quarterly Tariff Adjustment (QTA)';

  @override
  String get tariffInfoQtaDesc =>
      'A charge announced quarterly by NEPRA to adjust for changes in the cost of electricity generation.';

  @override
  String get tariffInfoTaxTitle => 'GST & Other Taxes';

  @override
  String get tariffInfoTaxDesc =>
      '18% GST is applied on the energy charge. Other levies may also appear on your physical bill.';

  @override
  String get tariffInfoFixedTitle => 'Fixed Monthly Charge';

  @override
  String get tariffInfoFixedDesc =>
      'A fixed amount charged every month regardless of how much electricity you use.';

  @override
  String get exportTitle => 'Export Data';

  @override
  String get exportPdf => 'Export as PDF';

  @override
  String get exportExcel => 'Export as Excel';

  @override
  String get exportComingSoon =>
      'Export feature coming soon in the next update.';

  @override
  String get aboutTitle => 'About & Help';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutHowToRead => 'How to Read Your Physical Meter';

  @override
  String get aboutHowToReadDesc =>
      'Your electricity meter shows a 5 or 6 digit number. Write down the number shown (ignoring any digits after a decimal point). This is your current reading in kWh (units).';

  @override
  String get aboutFaq => 'Frequently Asked Questions';

  @override
  String get faqQ1 => 'Why does my estimated bill differ from the actual bill?';

  @override
  String get faqA1 =>
      'Your actual bill includes FPA, QTA, taxes, and other DISCO charges that vary monthly and cannot be predicted exactly. The app gives you the best estimate based on slab rates alone.';

  @override
  String get faqQ2 => 'What is Protected vs Non-Protected?';

  @override
  String get faqA2 =>
      'If you use 200 units or fewer per month, you get subsidised Protected rates. Above 200 units, you pay the full Non-Protected commercial rate — which can be 2–3× higher for the same units.';

  @override
  String get faqQ3 => 'Can I track multiple meters?';

  @override
  String get faqA3 =>
      'Yes. Add a meter for each connection — home, shop, office, or rental — from the Manage Meters screen.';

  @override
  String get privacyTitle => 'Data & Privacy';

  @override
  String get privacyDesc =>
      'Bijli Hisab stores your meter readings and bill estimates securely in Firebase Firestore under your account. No one else can access your data.';

  @override
  String get privacyWhatStored => 'What We Store';

  @override
  String get privacyWhatStoredDesc =>
      'Meter names, readings, calculated bill estimates, and your app preferences. We do not store your actual bills or any payment information.';

  @override
  String get privacyDeleteAccount => 'Delete My Account & Data';

  @override
  String get privacyDeleteConfirm => 'Delete Everything';

  @override
  String get privacyDeleteWarning =>
      'This will permanently delete your account and all your meter history from our servers. This cannot be undone.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNoInternet => 'No internet connection';

  @override
  String get errorNoInternetDesc =>
      'Bijli Hisab needs internet to load and save your latest Firestore data. Check your connection and try again.';

  @override
  String get errorInvalidReading => 'Please enter a valid reading number.';

  @override
  String get errorReadingTooLow =>
      'Reading cannot be lower than the previous reading.';

  @override
  String get errorDuplicateReading =>
      'A reading for this date already exists. Do you want to overwrite it?';

  @override
  String get errorAccountAlreadyLinked =>
      'This account is already linked to another Bijli Hisab profile. Please sign out and sign in with that account instead.';

  @override
  String get errorEmailInUse =>
      'This email is already registered. Please sign in instead.';

  @override
  String get errorWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get errorInvalidEmail => 'Please enter a valid email address.';

  @override
  String get signInPromptTitle => 'Protect Your Data';

  @override
  String signInPromptBody(int count) {
    return 'You\'ve logged $count readings. Sign in to keep them safe if you reinstall the app.';
  }

  @override
  String get signInPromptAction => 'Save My Data';

  @override
  String get signInPromptDismiss => 'Not Now';

  @override
  String get offlineBanner => 'Offline — showing cached data';

  @override
  String ratesLastUpdated(String date) {
    return 'Rates last updated: $date';
  }

  @override
  String get retry => 'Retry';

  @override
  String get dashboardLoadErrorDesc =>
      'We could not load your dashboard right now. Please try again.';
}
