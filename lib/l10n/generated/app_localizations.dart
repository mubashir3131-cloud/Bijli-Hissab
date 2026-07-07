import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Bijli Hisab'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Understand your bill, ahead of time.'**
  String get appTagline;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get langUrdu;

  /// No description provided for @btnContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get btnContinue;

  /// No description provided for @btnSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get btnSave;

  /// No description provided for @btnCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get btnCancel;

  /// No description provided for @btnEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get btnEdit;

  /// No description provided for @btnDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get btnDelete;

  /// No description provided for @btnDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get btnDone;

  /// No description provided for @btnSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get btnSkip;

  /// No description provided for @btnNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get btnNext;

  /// No description provided for @btnAddMeter.
  ///
  /// In en, this message translates to:
  /// **'Add Meter'**
  String get btnAddMeter;

  /// No description provided for @btnAddReading.
  ///
  /// In en, this message translates to:
  /// **'Add Reading'**
  String get btnAddReading;

  /// No description provided for @btnSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get btnSignIn;

  /// No description provided for @btnCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get btnCreateAccount;

  /// No description provided for @btnSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get btnSignOut;

  /// No description provided for @btnLinkAccount.
  ///
  /// In en, this message translates to:
  /// **'Save Your Data'**
  String get btnLinkAccount;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get splashLoading;

  /// No description provided for @langSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get langSelectTitle;

  /// No description provided for @langSelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings'**
  String get langSelectSubtitle;

  /// No description provided for @introTitle1.
  ///
  /// In en, this message translates to:
  /// **'Know Your Bill Before It Arrives'**
  String get introTitle1;

  /// No description provided for @introSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Enter your meter reading and see your estimated bill instantly.'**
  String get introSubtitle1;

  /// No description provided for @introTitle2.
  ///
  /// In en, this message translates to:
  /// **'Stay in the Protected Zone'**
  String get introTitle2;

  /// No description provided for @introSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'See exactly how many units you have left before your tariff increases.'**
  String get introSubtitle2;

  /// No description provided for @introTitle3.
  ///
  /// In en, this message translates to:
  /// **'Track Every Month'**
  String get introTitle3;

  /// No description provided for @introSubtitle3.
  ///
  /// In en, this message translates to:
  /// **'View your usage history and spot trends before they cost you.'**
  String get introSubtitle3;

  /// No description provided for @setupMetersTitle.
  ///
  /// In en, this message translates to:
  /// **'How many meters do you have?'**
  String get setupMetersTitle;

  /// No description provided for @setupMetersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can add more later.'**
  String get setupMetersSubtitle;

  /// No description provided for @meter1.
  ///
  /// In en, this message translates to:
  /// **'1 Meter'**
  String get meter1;

  /// No description provided for @meter2.
  ///
  /// In en, this message translates to:
  /// **'2 Meters'**
  String get meter2;

  /// No description provided for @meter3Plus.
  ///
  /// In en, this message translates to:
  /// **'3 or More'**
  String get meter3Plus;

  /// No description provided for @addMeterTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Meter'**
  String get addMeterTitle;

  /// No description provided for @meterName.
  ///
  /// In en, this message translates to:
  /// **'Meter Name'**
  String get meterName;

  /// No description provided for @meterNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, Shop, Office'**
  String get meterNameHint;

  /// No description provided for @meterType.
  ///
  /// In en, this message translates to:
  /// **'Meter Type'**
  String get meterType;

  /// No description provided for @meterTypeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get meterTypeHome;

  /// No description provided for @meterTypeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get meterTypeShop;

  /// No description provided for @meterTypeOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get meterTypeOffice;

  /// No description provided for @meterTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get meterTypeCustom;

  /// No description provided for @selectDisco.
  ///
  /// In en, this message translates to:
  /// **'Select Your DISCO'**
  String get selectDisco;

  /// No description provided for @discoHint.
  ///
  /// In en, this message translates to:
  /// **'Your electricity distribution company'**
  String get discoHint;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Consumer Category'**
  String get selectCategory;

  /// No description provided for @categoryLifeline.
  ///
  /// In en, this message translates to:
  /// **'Lifeline (up to 100 units)'**
  String get categoryLifeline;

  /// No description provided for @categoryProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected (up to 200 units)'**
  String get categoryProtected;

  /// No description provided for @categoryNonProtected.
  ///
  /// In en, this message translates to:
  /// **'Non-Protected (above 200 units)'**
  String get categoryNonProtected;

  /// No description provided for @categoryHelp.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Most households in cities are Protected.'**
  String get categoryHelp;

  /// No description provided for @billingCycleDay.
  ///
  /// In en, this message translates to:
  /// **'Billing Cycle Start Day'**
  String get billingCycleDay;

  /// No description provided for @billingCycleDayHint.
  ///
  /// In en, this message translates to:
  /// **'Day of month your cycle starts (e.g. 1, 5, 15)'**
  String get billingCycleDayHint;

  /// No description provided for @firstReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Current Reading'**
  String get firstReadingTitle;

  /// No description provided for @firstReadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is the number shown on your physical meter right now.'**
  String get firstReadingSubtitle;

  /// No description provided for @currentReading.
  ///
  /// In en, this message translates to:
  /// **'Current Reading'**
  String get currentReading;

  /// No description provided for @previousReading.
  ///
  /// In en, this message translates to:
  /// **'Previous Reading'**
  String get previousReading;

  /// No description provided for @readingDate.
  ///
  /// In en, this message translates to:
  /// **'Reading Date'**
  String get readingDate;

  /// No description provided for @readingUnit.
  ///
  /// In en, this message translates to:
  /// **'kWh (units)'**
  String get readingUnit;

  /// No description provided for @readingHint.
  ///
  /// In en, this message translates to:
  /// **'Enter meter reading'**
  String get readingHint;

  /// No description provided for @previousReadingHelp.
  ///
  /// In en, this message translates to:
  /// **'From your last bill or last month\'s reading'**
  String get previousReadingHelp;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Bijli Hisab'**
  String get homeTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good {time}'**
  String homeGreeting(String time);

  /// No description provided for @cycleProgress.
  ///
  /// In en, this message translates to:
  /// **'Day {elapsed} of {total} in this cycle'**
  String cycleProgress(int elapsed, int total);

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining'**
  String daysRemaining(int days);

  /// No description provided for @noReadingYet.
  ///
  /// In en, this message translates to:
  /// **'No reading entered yet for this cycle'**
  String get noReadingYet;

  /// No description provided for @addFirstReading.
  ///
  /// In en, this message translates to:
  /// **'Tap to add your first reading'**
  String get addFirstReading;

  /// No description provided for @unitsUsedSoFar.
  ///
  /// In en, this message translates to:
  /// **'{units} units used so far'**
  String unitsUsedSoFar(String units);

  /// No description provided for @costSoFar.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} so far'**
  String costSoFar(String amount);

  /// No description provided for @remainingProtected.
  ///
  /// In en, this message translates to:
  /// **'{units} units left to stay {tier}'**
  String remainingProtected(String units, String tier);

  /// No description provided for @crossedTier.
  ///
  /// In en, this message translates to:
  /// **'You are now {tier} for this cycle'**
  String crossedTier(String tier);

  /// No description provided for @projectionLine.
  ///
  /// In en, this message translates to:
  /// **'At {rate} units/day → projected {units} units by cycle-end'**
  String projectionLine(String rate, String units);

  /// No description provided for @projectedBill.
  ///
  /// In en, this message translates to:
  /// **'Projected bill: ≈ {amount}'**
  String projectedBill(String amount);

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate. Your actual bill may differ due to FPA, taxes & DISCO charges.'**
  String get disclaimer;

  /// No description provided for @disclaimerUrdu.
  ///
  /// In en, this message translates to:
  /// **'Yeh andaza hai. Asal bill FPA, taxes, aur DISCO charges ki wajah se mukhtalif ho sakta hai.'**
  String get disclaimerUrdu;

  /// No description provided for @statusGreen.
  ///
  /// In en, this message translates to:
  /// **'On Track'**
  String get statusGreen;

  /// No description provided for @statusOrange.
  ///
  /// In en, this message translates to:
  /// **'Approaching Limit'**
  String get statusOrange;

  /// No description provided for @statusRed.
  ///
  /// In en, this message translates to:
  /// **'Limit Exceeded'**
  String get statusRed;

  /// No description provided for @tierLifeline.
  ///
  /// In en, this message translates to:
  /// **'Lifeline'**
  String get tierLifeline;

  /// No description provided for @tierProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get tierProtected;

  /// No description provided for @tierNonProtected.
  ///
  /// In en, this message translates to:
  /// **'Non-Protected'**
  String get tierNonProtected;

  /// No description provided for @addReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Reading'**
  String get addReadingTitle;

  /// No description provided for @addReadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the reading shown on your meter'**
  String get addReadingSubtitle;

  /// No description provided for @previousReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous: {value} units on {date}'**
  String previousReadingLabel(String value, String date);

  /// No description provided for @rolloverTitle.
  ///
  /// In en, this message translates to:
  /// **'Meter Replaced or Rolled Over?'**
  String get rolloverTitle;

  /// No description provided for @rolloverMessage.
  ///
  /// In en, this message translates to:
  /// **'Your new reading ({current}) is lower than the previous reading ({previous}). Has the meter been replaced, or did it roll over from 9999?'**
  String rolloverMessage(String current, String previous);

  /// No description provided for @rolloverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, meter was replaced'**
  String get rolloverConfirm;

  /// No description provided for @rolloverCancel.
  ///
  /// In en, this message translates to:
  /// **'Go back and correct'**
  String get rolloverCancel;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading Confirmed'**
  String get confirmTitle;

  /// No description provided for @unitsConsumed.
  ///
  /// In en, this message translates to:
  /// **'{units} units consumed'**
  String unitsConsumed(String units);

  /// No description provided for @liveCost.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} this cycle so far'**
  String liveCost(String amount);

  /// No description provided for @meterDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Meter Details'**
  String get meterDetailTitle;

  /// No description provided for @cycleStats.
  ///
  /// In en, this message translates to:
  /// **'This Cycle'**
  String get cycleStats;

  /// No description provided for @historySection.
  ///
  /// In en, this message translates to:
  /// **'Past Readings'**
  String get historySection;

  /// No description provided for @billBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Breakdown'**
  String get billBreakdownTitle;

  /// No description provided for @energyCharge.
  ///
  /// In en, this message translates to:
  /// **'Energy Charge'**
  String get energyCharge;

  /// No description provided for @fixedCharge.
  ///
  /// In en, this message translates to:
  /// **'Fixed Monthly Charge'**
  String get fixedCharge;

  /// No description provided for @fpaCharge.
  ///
  /// In en, this message translates to:
  /// **'Fuel Price Adjustment (FPA)'**
  String get fpaCharge;

  /// No description provided for @qtaCharge.
  ///
  /// In en, this message translates to:
  /// **'Quarterly Tariff Adjustment (QTA)'**
  String get qtaCharge;

  /// No description provided for @gstCharge.
  ///
  /// In en, this message translates to:
  /// **'GST ({percent}%)'**
  String gstCharge(String percent);

  /// No description provided for @totalBill.
  ///
  /// In en, this message translates to:
  /// **'Estimated Total'**
  String get totalBill;

  /// No description provided for @slabLabel.
  ///
  /// In en, this message translates to:
  /// **'Slab {min}–{max} units'**
  String slabLabel(int min, int max);

  /// No description provided for @ratePerUnit.
  ///
  /// In en, this message translates to:
  /// **'@ Rs {rate}/unit'**
  String ratePerUnit(String rate);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @chartTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Chart'**
  String get chartTitle;

  /// No description provided for @last6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get last6Months;

  /// No description provided for @last12Months.
  ///
  /// In en, this message translates to:
  /// **'12 Months'**
  String get last12Months;

  /// No description provided for @comparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Comparison'**
  String get comparisonTitle;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get lastMonth;

  /// No description provided for @sameMonthLastYear.
  ///
  /// In en, this message translates to:
  /// **'Same Month Last Year'**
  String get sameMonthLastYear;

  /// No description provided for @yearlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Yearly Summary'**
  String get yearlyTitle;

  /// No description provided for @totalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total Units'**
  String get totalUnits;

  /// No description provided for @totalSpend.
  ///
  /// In en, this message translates to:
  /// **'Total Spend'**
  String get totalSpend;

  /// No description provided for @avgMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly Average'**
  String get avgMonthly;

  /// No description provided for @applianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appliance Calculator'**
  String get applianceTitle;

  /// No description provided for @applianceName.
  ///
  /// In en, this message translates to:
  /// **'Appliance'**
  String get applianceName;

  /// No description provided for @applianceWattage.
  ///
  /// In en, this message translates to:
  /// **'Wattage (W)'**
  String get applianceWattage;

  /// No description provided for @applianceDailyHours.
  ///
  /// In en, this message translates to:
  /// **'Daily Usage (hours)'**
  String get applianceDailyHours;

  /// No description provided for @applianceMonthlyUnits.
  ///
  /// In en, this message translates to:
  /// **'Monthly Units'**
  String get applianceMonthlyUnits;

  /// No description provided for @applianceMonthlyCost.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cost'**
  String get applianceMonthlyCost;

  /// No description provided for @addAppliance.
  ///
  /// In en, this message translates to:
  /// **'Add Appliance'**
  String get addAppliance;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get noNotifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All Read'**
  String get markAllRead;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsThemeSystem;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsDisco.
  ///
  /// In en, this message translates to:
  /// **'My DISCO'**
  String get settingsDisco;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsManageMeters.
  ///
  /// In en, this message translates to:
  /// **'Manage Meters'**
  String get settingsManageMeters;

  /// No description provided for @settingsTariffInfo.
  ///
  /// In en, this message translates to:
  /// **'Tariff Information'**
  String get settingsTariffInfo;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get settingsExport;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About & Help'**
  String get settingsAbout;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data & Privacy'**
  String get settingsPrivacy;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Account'**
  String get accountTitle;

  /// No description provided for @accountGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest Account'**
  String get accountGuest;

  /// No description provided for @accountGuestDesc.
  ///
  /// In en, this message translates to:
  /// **'Your data is saved to this device session. Sign in to protect it across reinstalls and devices.'**
  String get accountGuestDesc;

  /// No description provided for @accountLinked.
  ///
  /// In en, this message translates to:
  /// **'Account Linked'**
  String get accountLinked;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get accountGoogle;

  /// No description provided for @accountEmailSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In with Email'**
  String get accountEmailSignIn;

  /// No description provided for @accountWhySignIn.
  ///
  /// In en, this message translates to:
  /// **'Why sign in?'**
  String get accountWhySignIn;

  /// No description provided for @accountWhySignInDesc.
  ///
  /// In en, this message translates to:
  /// **'Signing in links your meter history to a permanent account. If you reinstall the app or switch phones, your data stays safe.'**
  String get accountWhySignInDesc;

  /// No description provided for @accountLinkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account saved! Your data is now protected.'**
  String get accountLinkSuccess;

  /// No description provided for @manageMetersTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Meters'**
  String get manageMetersTitle;

  /// No description provided for @archiveMeter.
  ///
  /// In en, this message translates to:
  /// **'Archive Meter'**
  String get archiveMeter;

  /// No description provided for @archivedMeters.
  ///
  /// In en, this message translates to:
  /// **'Archived Meters'**
  String get archivedMeters;

  /// No description provided for @restoreMeter.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreMeter;

  /// No description provided for @deleteMeterPermanent.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get deleteMeterPermanent;

  /// No description provided for @deleteMeterWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this meter and all its history. This cannot be undone.'**
  String get deleteMeterWarning;

  /// No description provided for @tariffInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding Your Electricity Bill'**
  String get tariffInfoTitle;

  /// No description provided for @tariffInfoLifelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifeline Category'**
  String get tariffInfoLifelineTitle;

  /// No description provided for @tariffInfoLifelineDesc.
  ///
  /// In en, this message translates to:
  /// **'Consumers using up to 100 units per month qualify for the lowest subsidised rate. This is the Lifeline category.'**
  String get tariffInfoLifelineDesc;

  /// No description provided for @tariffInfoProtectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Protected Category'**
  String get tariffInfoProtectedTitle;

  /// No description provided for @tariffInfoProtectedDesc.
  ///
  /// In en, this message translates to:
  /// **'Consumers using up to 200 units per month get protected (subsidised) rates. Once you cross 200 units, your entire bill switches to Non-Protected rates.'**
  String get tariffInfoProtectedDesc;

  /// No description provided for @tariffInfoNonProtTitle.
  ///
  /// In en, this message translates to:
  /// **'Non-Protected Category'**
  String get tariffInfoNonProtTitle;

  /// No description provided for @tariffInfoNonProtDesc.
  ///
  /// In en, this message translates to:
  /// **'Consumers using over 200 units per month pay the full commercial rate — which is significantly higher. Each additional slab of 100 units has a progressively higher rate.'**
  String get tariffInfoNonProtDesc;

  /// No description provided for @tariffInfoFpaTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel Price Adjustment (FPA)'**
  String get tariffInfoFpaTitle;

  /// No description provided for @tariffInfoFpaDesc.
  ///
  /// In en, this message translates to:
  /// **'Added monthly by your DISCO based on the cost of fuel used to generate electricity. It can be positive (adding to your bill) or negative (reducing it). Announced monthly.'**
  String get tariffInfoFpaDesc;

  /// No description provided for @tariffInfoQtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Quarterly Tariff Adjustment (QTA)'**
  String get tariffInfoQtaTitle;

  /// No description provided for @tariffInfoQtaDesc.
  ///
  /// In en, this message translates to:
  /// **'A charge announced quarterly by NEPRA to adjust for changes in the cost of electricity generation.'**
  String get tariffInfoQtaDesc;

  /// No description provided for @tariffInfoTaxTitle.
  ///
  /// In en, this message translates to:
  /// **'GST & Other Taxes'**
  String get tariffInfoTaxTitle;

  /// No description provided for @tariffInfoTaxDesc.
  ///
  /// In en, this message translates to:
  /// **'18% GST is applied on the energy charge. Other levies may also appear on your physical bill.'**
  String get tariffInfoTaxDesc;

  /// No description provided for @tariffInfoFixedTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed Monthly Charge'**
  String get tariffInfoFixedTitle;

  /// No description provided for @tariffInfoFixedDesc.
  ///
  /// In en, this message translates to:
  /// **'A fixed amount charged every month regardless of how much electricity you use.'**
  String get tariffInfoFixedDesc;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportTitle;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export as Excel'**
  String get exportExcel;

  /// No description provided for @exportComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Export feature coming soon in the next update.'**
  String get exportComingSoon;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About & Help'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutHowToRead.
  ///
  /// In en, this message translates to:
  /// **'How to Read Your Physical Meter'**
  String get aboutHowToRead;

  /// No description provided for @aboutHowToReadDesc.
  ///
  /// In en, this message translates to:
  /// **'Your electricity meter shows a 5 or 6 digit number. Write down the number shown (ignoring any digits after a decimal point). This is your current reading in kWh (units).'**
  String get aboutHowToReadDesc;

  /// No description provided for @aboutFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get aboutFaq;

  /// No description provided for @faqQ1.
  ///
  /// In en, this message translates to:
  /// **'Why does my estimated bill differ from the actual bill?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In en, this message translates to:
  /// **'Your actual bill includes FPA, QTA, taxes, and other DISCO charges that vary monthly and cannot be predicted exactly. The app gives you the best estimate based on slab rates alone.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In en, this message translates to:
  /// **'What is Protected vs Non-Protected?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In en, this message translates to:
  /// **'If you use 200 units or fewer per month, you get subsidised Protected rates. Above 200 units, you pay the full Non-Protected commercial rate — which can be 2–3× higher for the same units.'**
  String get faqA2;

  /// No description provided for @faqQ3.
  ///
  /// In en, this message translates to:
  /// **'Can I track multiple meters?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In en, this message translates to:
  /// **'Yes. Add a meter for each connection — home, shop, office, or rental — from the Manage Meters screen.'**
  String get faqA3;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Data & Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyDesc.
  ///
  /// In en, this message translates to:
  /// **'Bijli Hisab stores your meter readings and bill estimates securely in Firebase Firestore under your account. No one else can access your data.'**
  String get privacyDesc;

  /// No description provided for @privacyWhatStored.
  ///
  /// In en, this message translates to:
  /// **'What We Store'**
  String get privacyWhatStored;

  /// No description provided for @privacyWhatStoredDesc.
  ///
  /// In en, this message translates to:
  /// **'Meter names, readings, calculated bill estimates, and your app preferences. We do not store your actual bills or any payment information.'**
  String get privacyWhatStoredDesc;

  /// No description provided for @privacyDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account & Data'**
  String get privacyDeleteAccount;

  /// No description provided for @privacyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete Everything'**
  String get privacyDeleteConfirm;

  /// No description provided for @privacyDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your account and all your meter history from our servers. This cannot be undone.'**
  String get privacyDeleteWarning;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNoInternet;

  /// No description provided for @errorNoInternetDesc.
  ///
  /// In en, this message translates to:
  /// **'Bijli Hisab needs internet to load and save your latest Firestore data. Check your connection and try again.'**
  String get errorNoInternetDesc;

  /// No description provided for @errorInvalidReading.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid reading number.'**
  String get errorInvalidReading;

  /// No description provided for @errorReadingTooLow.
  ///
  /// In en, this message translates to:
  /// **'Reading cannot be lower than the previous reading.'**
  String get errorReadingTooLow;

  /// No description provided for @errorDuplicateReading.
  ///
  /// In en, this message translates to:
  /// **'A reading for this date already exists. Do you want to overwrite it?'**
  String get errorDuplicateReading;

  /// No description provided for @errorAccountAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This account is already linked to another Bijli Hisab profile. Please sign out and sign in with that account instead.'**
  String get errorAccountAlreadyLinked;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please sign in instead.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get errorWeakPassword;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @signInPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect Your Data'**
  String get signInPromptTitle;

  /// No description provided for @signInPromptBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve logged {count} readings. Sign in to keep them safe if you reinstall the app.'**
  String signInPromptBody(int count);

  /// No description provided for @signInPromptAction.
  ///
  /// In en, this message translates to:
  /// **'Save My Data'**
  String get signInPromptAction;

  /// No description provided for @signInPromptDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get signInPromptDismiss;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing cached data'**
  String get offlineBanner;

  /// No description provided for @ratesLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Rates last updated: {date}'**
  String ratesLastUpdated(String date);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dashboardLoadErrorDesc.
  ///
  /// In en, this message translates to:
  /// **'We could not load your dashboard right now. Please try again.'**
  String get dashboardLoadErrorDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
