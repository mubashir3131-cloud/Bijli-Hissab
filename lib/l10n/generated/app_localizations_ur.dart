// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'بجلی حساب';

  @override
  String get appTagline => 'اپنا بل سمجھیں، پہلے سے۔';

  @override
  String get langEnglish => 'English';

  @override
  String get langUrdu => 'اردو';

  @override
  String get btnContinue => 'آگے بڑھیں';

  @override
  String get btnSave => 'محفوظ کریں';

  @override
  String get btnCancel => 'منسوخ';

  @override
  String get btnEdit => 'ترمیم';

  @override
  String get btnDelete => 'حذف کریں';

  @override
  String get btnDone => 'مکمل';

  @override
  String get btnSkip => 'چھوڑیں';

  @override
  String get btnNext => 'اگلا';

  @override
  String get btnAddMeter => 'میٹر شامل کریں';

  @override
  String get btnAddReading => 'ریڈنگ شامل کریں';

  @override
  String get btnSignIn => 'سائن ان';

  @override
  String get btnCreateAccount => 'اکاؤنٹ بنائیں';

  @override
  String get btnSignOut => 'سائن آوٹ';

  @override
  String get btnLinkAccount => 'ڈیٹا محفوظ کریں';

  @override
  String get splashLoading => 'لوڈ ہو رہا ہے...';

  @override
  String get langSelectTitle => 'زبان منتخب کریں';

  @override
  String get langSelectSubtitle => 'آپ بعد میں سیٹنگز میں تبدیل کر سکتے ہیں';

  @override
  String get introTitle1 => 'بل آنے سے پہلے جانیں';

  @override
  String get introSubtitle1 => 'میٹر ریڈنگ درج کریں اور فوری تخمینی بل دیکھیں۔';

  @override
  String get introTitle2 => 'محفوظ زون میں رہیں';

  @override
  String get introSubtitle2 =>
      'دیکھیں کہ ٹیرف بڑھنے سے پہلے کتنے یونٹ باقی ہیں۔';

  @override
  String get introTitle3 => 'ہر ماہ ٹریک کریں';

  @override
  String get introSubtitle3 =>
      'استعمال کی تاریخ دیکھیں اور رجحانات کو پہچانیں۔';

  @override
  String get setupMetersTitle => 'آپ کے کتنے میٹر ہیں؟';

  @override
  String get setupMetersSubtitle => 'آپ بعد میں مزید شامل کر سکتے ہیں۔';

  @override
  String get meter1 => '۱ میٹر';

  @override
  String get meter2 => '۲ میٹر';

  @override
  String get meter3Plus => '۳ یا زیادہ';

  @override
  String get addMeterTitle => 'میٹر سیٹ کریں';

  @override
  String get meterName => 'میٹر کا نام';

  @override
  String get meterNameHint => 'مثلاً: گھر، دکان، دفتر';

  @override
  String get meterType => 'میٹر کی قسم';

  @override
  String get meterTypeHome => 'گھر';

  @override
  String get meterTypeShop => 'دکان';

  @override
  String get meterTypeOffice => 'دفتر';

  @override
  String get meterTypeCustom => 'کسٹم';

  @override
  String get selectDisco => 'اپنا DISCO منتخب کریں';

  @override
  String get discoHint => 'آپ کی بجلی تقسیم کمپنی';

  @override
  String get selectCategory => 'صارف کیٹیگری';

  @override
  String get categoryLifeline => 'لائف لائن (۱۰۰ یونٹ تک)';

  @override
  String get categoryProtected => 'پروٹیکٹڈ (۲۰۰ یونٹ تک)';

  @override
  String get categoryNonProtected => 'غیر محفوظ (۲۰۰ سے زیادہ)';

  @override
  String get categoryHelp => 'یقین نہیں؟ شہروں کے زیادہ تر گھر پروٹیکٹڈ ہیں۔';

  @override
  String get billingCycleDay => 'بلنگ سائیکل شروع ہونے کا دن';

  @override
  String get billingCycleDayHint => 'مہینے کا وہ دن جب سائیکل شروع ہوتا ہے';

  @override
  String get firstReadingTitle => 'موجودہ ریڈنگ درج کریں';

  @override
  String get firstReadingSubtitle =>
      'یہ وہ نمبر ہے جو ابھی آپ کے فزیکل میٹر پر دکھ رہا ہے۔';

  @override
  String get currentReading => 'موجودہ ریڈنگ';

  @override
  String get previousReading => 'پچھلی ریڈنگ';

  @override
  String get readingDate => 'ریڈنگ کی تاریخ';

  @override
  String get readingUnit => 'kWh (یونٹ)';

  @override
  String get readingHint => 'میٹر ریڈنگ درج کریں';

  @override
  String get previousReadingHelp => 'پچھلے بل یا گزشتہ مہینے کی ریڈنگ سے';

  @override
  String get homeTitle => 'بجلی حساب';

  @override
  String homeGreeting(String time) {
    return 'خوش آمدید';
  }

  @override
  String cycleProgress(int elapsed, int total) {
    return 'سائیکل کا دن $elapsed از $total';
  }

  @override
  String daysRemaining(int days) {
    return '$days دن باقی';
  }

  @override
  String get noReadingYet => 'اس سائیکل میں ابھی کوئی ریڈنگ نہیں';

  @override
  String get addFirstReading => 'پہلی ریڈنگ شامل کریں';

  @override
  String unitsUsedSoFar(String units) {
    return 'اب تک $units یونٹ استعمال';
  }

  @override
  String costSoFar(String amount) {
    return '≈ اب تک $amount';
  }

  @override
  String remainingProtected(String units, String tier) {
    return '$tier رہنے کے لیے $units یونٹ باقی';
  }

  @override
  String crossedTier(String tier) {
    return 'آپ اس ماہ $tier زمرے میں آ گئے ہیں';
  }

  @override
  String projectionLine(String rate, String units) {
    return 'روزانہ اوسط $rate یونٹ → ماہ کے آخر تک تخمیناً $units یونٹ';
  }

  @override
  String projectedBill(String amount) {
    return 'تخمینی بل: ≈ $amount';
  }

  @override
  String get disclaimer =>
      'یہ ایک اندازہ ہے۔ اصل بل FPA، ٹیکس اور DISCO چارجز کی وجہ سے مختلف ہو سکتا ہے۔';

  @override
  String get disclaimerUrdu =>
      'Yeh andaza hai. Asal bill FPA, taxes, aur DISCO charges ki wajah se mukhtalif ho sakta hai.';

  @override
  String get statusGreen => 'محفوظ';

  @override
  String get statusOrange => 'حد قریب ہے';

  @override
  String get statusRed => 'حد عبور';

  @override
  String get tierLifeline => 'لائف لائن';

  @override
  String get tierProtected => 'پروٹیکٹڈ';

  @override
  String get tierNonProtected => 'غیر محفوظ';

  @override
  String get addReadingTitle => 'نئی ریڈنگ شامل کریں';

  @override
  String get addReadingSubtitle => 'اپنے میٹر پر دکھائی گئی ریڈنگ درج کریں';

  @override
  String previousReadingLabel(String value, String date) {
    return 'پچھلی: $value یونٹ - $date';
  }

  @override
  String get rolloverTitle => 'میٹر تبدیل یا رول اوور؟';

  @override
  String rolloverMessage(String current, String previous) {
    return 'نئی ریڈنگ ($current) پچھلی ریڈنگ ($previous) سے کم ہے۔ کیا میٹر تبدیل کیا گیا ہے؟';
  }

  @override
  String get rolloverConfirm => 'ہاں، میٹر تبدیل ہوا';

  @override
  String get rolloverCancel => 'واپس جائیں اور درست کریں';

  @override
  String get confirmTitle => 'ریڈنگ تصدیق شدہ';

  @override
  String unitsConsumed(String units) {
    return '$units یونٹ استعمال';
  }

  @override
  String liveCost(String amount) {
    return '≈ اس سائیکل میں اب تک $amount';
  }

  @override
  String get meterDetailTitle => 'میٹر کی تفصیل';

  @override
  String get cycleStats => 'اس سائیکل میں';

  @override
  String get historySection => 'پچھلی ریڈنگز';

  @override
  String get billBreakdownTitle => 'بل کی تفصیل';

  @override
  String get energyCharge => 'توانائی چارج';

  @override
  String get fixedCharge => 'ماہانہ مقررہ چارج';

  @override
  String get fpaCharge => 'ایندھن قیمت ایڈجسٹمنٹ (FPA)';

  @override
  String get qtaCharge => 'سہ ماہی ٹیرف ایڈجسٹمنٹ (QTA)';

  @override
  String gstCharge(String percent) {
    return 'GST ($percent%)';
  }

  @override
  String get totalBill => 'تخمینی کل رقم';

  @override
  String slabLabel(int min, int max) {
    return 'سلیب $min–$max یونٹ';
  }

  @override
  String ratePerUnit(String rate) {
    return '@ روپے $rate/یونٹ';
  }

  @override
  String get historyTitle => 'تاریخ';

  @override
  String get chartTitle => 'استعمال کا چارٹ';

  @override
  String get last6Months => '6 ماہ';

  @override
  String get last12Months => '12 ماہ';

  @override
  String get comparisonTitle => 'بل موازنہ';

  @override
  String get thisMonth => 'اس ماہ';

  @override
  String get lastMonth => 'گزشتہ ماہ';

  @override
  String get sameMonthLastYear => 'پچھلے سال اسی ماہ';

  @override
  String get yearlyTitle => 'سالانہ خلاصہ';

  @override
  String get totalUnits => 'کل یونٹ';

  @override
  String get totalSpend => 'کل خرچ';

  @override
  String get avgMonthly => 'ماہانہ اوسط';

  @override
  String get applianceTitle => 'آلات کیلکولیٹر';

  @override
  String get applianceName => 'آلہ';

  @override
  String get applianceWattage => 'واٹیج (W)';

  @override
  String get applianceDailyHours => 'روزانہ استعمال (گھنٹے)';

  @override
  String get applianceMonthlyUnits => 'ماہانہ یونٹ';

  @override
  String get applianceMonthlyCost => 'ماہانہ خرچ';

  @override
  String get addAppliance => 'آلہ شامل کریں';

  @override
  String get notificationsTitle => 'اطلاعات';

  @override
  String get noNotifications => 'ابھی کوئی اطلاع نہیں';

  @override
  String get markAllRead => 'سب پڑھا نشان کریں';

  @override
  String get settingsTitle => 'سیٹنگز';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get settingsThemeLight => 'لائٹ';

  @override
  String get settingsThemeDark => 'ڈارک';

  @override
  String get settingsThemeSystem => 'سسٹم ڈیفالٹ';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsNotifications => 'اطلاعات';

  @override
  String get settingsNotificationsOn => 'فعال';

  @override
  String get settingsNotificationsOff => 'غیر فعال';

  @override
  String get settingsDisco => 'میرا DISCO';

  @override
  String get settingsAccount => 'اکاؤنٹ';

  @override
  String get settingsManageMeters => 'میٹر منظم کریں';

  @override
  String get settingsTariffInfo => 'ٹیرف معلومات';

  @override
  String get settingsExport => 'ڈیٹا ایکسپورٹ';

  @override
  String get settingsAbout => 'معلومات اور مدد';

  @override
  String get settingsPrivacy => 'ڈیٹا اور پرائیویسی';

  @override
  String get accountTitle => 'آپ کا اکاؤنٹ';

  @override
  String get accountGuest => 'مہمان اکاؤنٹ';

  @override
  String get accountGuestDesc =>
      'آپ کا ڈیٹا اس سیشن میں محفوظ ہے۔ سائن ان کریں تاکہ دوبارہ انسٹال پر بھی محفوظ رہے۔';

  @override
  String get accountLinked => 'اکاؤنٹ لنک شدہ';

  @override
  String get accountEmail => 'ای میل';

  @override
  String get accountGoogle => 'گوگل سے جاری رکھیں';

  @override
  String get accountEmailSignIn => 'ای میل سے سائن ان';

  @override
  String get accountWhySignIn => 'سائن ان کیوں؟';

  @override
  String get accountWhySignInDesc =>
      'سائن ان کرنے سے آپ کی ریڈنگ تاریخ مستقل اکاؤنٹ سے جڑ جاتی ہے۔ فون تبدیل ہو یا ایپ دوبارہ انسٹال ہو، ڈیٹا محفوظ رہتا ہے۔';

  @override
  String get accountLinkSuccess => 'اکاؤنٹ محفوظ! آپ کا ڈیٹا اب محفوظ ہے۔';

  @override
  String get manageMetersTitle => 'میٹر منظم کریں';

  @override
  String get archiveMeter => 'میٹر آرکائیو کریں';

  @override
  String get archivedMeters => 'آرکائیو میٹر';

  @override
  String get restoreMeter => 'بحال کریں';

  @override
  String get deleteMeterPermanent => 'مستقل حذف کریں';

  @override
  String get deleteMeterWarning =>
      'اس سے یہ میٹر اور اس کی تمام تاریخ مستقل طور پر حذف ہو جائے گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get tariffInfoTitle => 'بجلی کا بل سمجھیں';

  @override
  String get tariffInfoLifelineTitle => 'لائف لائن کیٹیگری';

  @override
  String get tariffInfoLifelineDesc =>
      'جو صارفین ماہانہ ۱۰۰ یونٹ یا کم استعمال کرتے ہیں انہیں سب سے کم سبسیڈی والی شرح ملتی ہے۔';

  @override
  String get tariffInfoProtectedTitle => 'پروٹیکٹڈ کیٹیگری';

  @override
  String get tariffInfoProtectedDesc =>
      'جو صارفین ماہانہ ۲۰۰ یونٹ یا کم استعمال کرتے ہیں انہیں محفوظ (سبسیڈی) شرحیں ملتی ہیں۔ ۲۰۰ سے زیادہ ہونے پر پورا بل غیر محفوظ شرح پر آتا ہے۔';

  @override
  String get tariffInfoNonProtTitle => 'غیر محفوظ کیٹیگری';

  @override
  String get tariffInfoNonProtDesc =>
      'جو صارفین ماہانہ ۲۰۰ سے زیادہ یونٹ استعمال کرتے ہیں وہ مکمل تجارتی شرح ادا کرتے ہیں — جو کافی زیادہ ہو سکتی ہے۔';

  @override
  String get tariffInfoFpaTitle => 'ایندھن قیمت ایڈجسٹمنٹ (FPA)';

  @override
  String get tariffInfoFpaDesc =>
      'ہر ماہ آپ کا DISCO بجلی پیدا کرنے کے ایندھن کی لاگت کی بنیاد پر یہ رقم وصول کرتا ہے۔ ہر ماہ تبدیل ہو سکتی ہے۔';

  @override
  String get tariffInfoQtaTitle => 'سہ ماہی ٹیرف ایڈجسٹمنٹ (QTA)';

  @override
  String get tariffInfoQtaDesc =>
      'NEPRA ہر تین ماہ میں بجلی پیدا کرنے کی لاگت میں تبدیلی کے مطابق یہ ایڈجسٹمنٹ کرتا ہے۔';

  @override
  String get tariffInfoTaxTitle => 'GST اور دیگر ٹیکس';

  @override
  String get tariffInfoTaxDesc =>
      'توانائی چارج پر ۱۸ فیصد GST لگتا ہے۔ دیگر لیویز بھی اصل بل پر ہو سکتی ہیں۔';

  @override
  String get tariffInfoFixedTitle => 'ماہانہ مقررہ چارج';

  @override
  String get tariffInfoFixedDesc =>
      'یہ رقم ہر ماہ وصول کی جاتی ہے چاہے بجلی کتنی بھی استعمال ہو۔';

  @override
  String get exportTitle => 'ڈیٹا ایکسپورٹ';

  @override
  String get exportPdf => 'PDF میں ایکسپورٹ';

  @override
  String get exportExcel => 'Excel میں ایکسپورٹ';

  @override
  String get exportComingSoon => 'ایکسپورٹ سہولت اگلے اپڈیٹ میں آئے گی۔';

  @override
  String get aboutTitle => 'معلومات اور مدد';

  @override
  String aboutVersion(String version) {
    return 'ورژن $version';
  }

  @override
  String get aboutHowToRead => 'فزیکل میٹر کیسے پڑھیں';

  @override
  String get aboutHowToReadDesc =>
      'آپ کے بجلی کے میٹر پر ۵ یا ۶ ہندسوں کا نمبر دکھتا ہے۔ وہ نمبر لکھیں (اعشاریہ کے بعد والے ہندسے چھوڑ دیں)۔ یہ آپ کی موجودہ ریڈنگ kWh (یونٹ) میں ہے۔';

  @override
  String get aboutFaq => 'اکثر پوچھے گئے سوالات';

  @override
  String get faqQ1 => 'میرا تخمینی بل اصل بل سے مختلف کیوں ہے؟';

  @override
  String get faqA1 =>
      'اصل بل میں FPA، QTA، ٹیکس اور دیگر DISCO چارجز شامل ہوتے ہیں جو ہر ماہ مختلف ہوتے ہیں۔';

  @override
  String get faqQ2 => 'پروٹیکٹڈ اور غیر محفوظ میں فرق کیا ہے؟';

  @override
  String get faqA2 =>
      'اگر آپ ماہانہ ۲۰۰ یونٹ یا کم استعمال کریں تو آپ سبسیڈی والی پروٹیکٹڈ شرحیں پاتے ہیں۔ ۲۰۰ سے اوپر جانے پر مکمل غیر محفوظ شرح لگتی ہے۔';

  @override
  String get faqQ3 => 'کیا میں ایک سے زیادہ میٹر ٹریک کر سکتا ہوں؟';

  @override
  String get faqA3 =>
      'جی ہاں۔ گھر، دکان، دفتر یا کرایے — ہر کنیکشن کے لیے الگ میٹر شامل کریں۔';

  @override
  String get privacyTitle => 'ڈیٹا اور پرائیویسی';

  @override
  String get privacyDesc =>
      'بجلی حساب آپ کی میٹر ریڈنگز اور بل کا تخمینہ Firebase Firestore میں محفوظ رکھتا ہے۔ کوئی اور آپ کا ڈیٹا نہیں دیکھ سکتا۔';

  @override
  String get privacyWhatStored => 'ہم کیا محفوظ کرتے ہیں';

  @override
  String get privacyWhatStoredDesc =>
      'میٹر کے نام، ریڈنگز، تخمینی بل اور ترجیحات۔ اصل بل یا ادائیگی کی معلومات محفوظ نہیں کی جاتیں۔';

  @override
  String get privacyDeleteAccount => 'میرا اکاؤنٹ اور ڈیٹا حذف کریں';

  @override
  String get privacyDeleteConfirm => 'سب کچھ حذف کریں';

  @override
  String get privacyDeleteWarning =>
      'اس سے آپ کا اکاؤنٹ اور تمام میٹر تاریخ ہمارے سرورز سے مستقل طور پر حذف ہو جائے گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get errorGeneric => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get errorNoInternet => 'انٹرنیٹ کنیکشن نہیں';

  @override
  String get errorNoInternetDesc =>
      'بجلی حساب کو آپ کا تازہ Firestore ڈیٹا لوڈ اور محفوظ کرنے کے لیے انٹرنیٹ چاہیے۔ کنیکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get errorInvalidReading => 'براہ کرم درست ریڈنگ نمبر درج کریں۔';

  @override
  String get errorReadingTooLow => 'ریڈنگ پچھلی ریڈنگ سے کم نہیں ہو سکتی۔';

  @override
  String get errorDuplicateReading =>
      'اس تاریخ کی ریڈنگ پہلے سے موجود ہے۔ کیا آپ اسے تبدیل کرنا چاہتے ہیں؟';

  @override
  String get errorAccountAlreadyLinked =>
      'یہ اکاؤنٹ پہلے سے کسی اور بجلی حساب پروفائل سے جڑا ہوا ہے۔';

  @override
  String get errorEmailInUse =>
      'یہ ای میل پہلے سے رجسٹرڈ ہے۔ براہ کرم سائن ان کریں۔';

  @override
  String get errorWeakPassword => 'پاس ورڈ کم از کم ۶ حروف کا ہونا چاہیے۔';

  @override
  String get errorInvalidEmail => 'براہ کرم درست ای میل درج کریں۔';

  @override
  String get signInPromptTitle => 'اپنا ڈیٹا محفوظ کریں';

  @override
  String signInPromptBody(int count) {
    return 'آپ نے $count ریڈنگز درج کی ہیں۔ سائن ان کریں تاکہ دوبارہ انسٹال پر بھی محفوظ رہیں۔';
  }

  @override
  String get signInPromptAction => 'میرا ڈیٹا محفوظ کریں';

  @override
  String get signInPromptDismiss => 'ابھی نہیں';

  @override
  String get offlineBanner => 'آف لائن — کیشڈ ڈیٹا دکھایا جا رہا ہے';

  @override
  String ratesLastUpdated(String date) {
    return 'شرحیں آخری بار اپ ڈیٹ: $date';
  }

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get dashboardLoadErrorDesc =>
      'اس وقت ڈیش بورڈ لوڈ نہیں ہو سکا۔ براہ کرم دوبارہ کوشش کریں۔';
}
