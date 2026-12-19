// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ڈرائیو ساتھی';

  @override
  String get navHome => 'ہوم';

  @override
  String get navHistory => 'ریکارڈ';

  @override
  String get navReports => 'رپورٹس';

  @override
  String get navReminders => 'یاد دہانیاں';

  @override
  String get navVehicles => 'گاڑیاں';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get quickLogTitle => 'فوری اندراج';

  @override
  String get actionContinue => 'آگے بڑھیں';

  @override
  String get actionBack => 'واپس';

  @override
  String get actionChange => 'تبدیل کریں';

  @override
  String get actionStart => 'شروع کریں';

  @override
  String get actionSave => 'محفوظ کریں';

  @override
  String get actionSeeAll => 'سب دیکھیں';

  @override
  String get actionClose => 'بند کریں';

  @override
  String stepOf(int current, int total) {
    return 'مرحلہ $current از $total';
  }

  @override
  String get onboardingLanguageTitle => 'اپنی زبان منتخب کریں';

  @override
  String get onboardingLanguageBody =>
      'آپ اسے کسی بھی وقت ترتیبات میں بدل سکتے ہیں۔';

  @override
  String get onboardingRegionTitle => 'اپنے علاقے کی تصدیق کریں';

  @override
  String get onboardingRegionAskTitle => 'آپ کہاں گاڑی چلاتے ہیں؟';

  @override
  String get regionSourceSim => 'آپ کے سم کارڈ سے معلوم کیا گیا';

  @override
  String get regionSourceNetwork => 'آپ کے موبائل نیٹ ورک سے معلوم کیا گیا';

  @override
  String get regionSourceRoaming => 'آپ کی سم اور نیٹ ورک مختلف ممالک کے ہیں۔';

  @override
  String get regionSourceTimeZone => 'یہ اندازہ ہے، براہِ کرم دیکھ لیں۔';

  @override
  String get regionSourceUnknown => 'اسی سے آپ کی کرنسی اور اکائیاں طے ہوں گی۔';

  @override
  String get fieldCountry => 'ملک';

  @override
  String get countryPlaceholder => 'اپنا ملک چنیں';

  @override
  String get fieldCurrency => 'کرنسی';

  @override
  String get fieldDistanceUnit => 'فاصلہ';

  @override
  String get fieldEfficiencyUnit => 'مائلیج کس طرح دکھائیں';

  @override
  String get unitKilometres => 'کلومیٹر';

  @override
  String get unitMiles => 'میل';

  @override
  String get onboardingVehicleTitle => 'اپنی پہلی گاڑی شامل کریں';

  @override
  String get onboardingVehicleBody =>
      'اخراجات اور یاد دہانیاں یہیں سے شروع ہوتی ہیں۔ مزید گاڑیاں بعد میں شامل کر سکتے ہیں۔';

  @override
  String get vehicleTypeCar => 'کار';

  @override
  String get vehicleTypeBike => 'بائیک';

  @override
  String get vehicleTypeEv => 'الیکٹرک';

  @override
  String get defaultVehicleNameCar => 'میری کار';

  @override
  String get defaultVehicleNameBike => 'میری بائیک';

  @override
  String get defaultVehicleNameEv => 'میری الیکٹرک گاڑی';

  @override
  String get fieldVehicleName => 'نام';

  @override
  String get fieldVehicleNameHint => 'مثلاً ہونڈا سٹی';

  @override
  String get fieldPlate => 'نمبر پلیٹ (اختیاری)';

  @override
  String get fieldFuelType => 'ایندھن';

  @override
  String get fieldOdometer => 'میٹر ریڈنگ';

  @override
  String get fieldOdometerHint => 'میٹر پر اس وقت جو لکھا ہے';

  @override
  String get suggestedRemindersTitle => 'تجویز کردہ یاد دہانیاں آن کریں';

  @override
  String get suggestedRemindersBody =>
      'آئل چینج، انشورنس اور ٹوکن ٹیکس، وقت سے پہلے اطلاع کے ساتھ۔';

  @override
  String get fuelPetrol => 'پیٹرول';

  @override
  String get fuelDiesel => 'ڈیزل';

  @override
  String get fuelCng => 'سی این جی';

  @override
  String get fuelLpg => 'ایل پی جی';

  @override
  String get fuelElectric => 'بجلی';

  @override
  String get unitLitreShort => 'لیٹر';

  @override
  String get unitKgShort => 'کلو';

  @override
  String get unitKwhShort => 'kWh';

  @override
  String get unitKmShort => 'کلومیٹر';

  @override
  String get unitMiShort => 'میل';

  @override
  String get dashboardSpentThisMonth => 'اس مہینے کا خرچ';

  @override
  String dashboardVsLastMonth(String change) {
    return 'پچھلے مہینے کے مقابلے میں $change';
  }

  @override
  String statCostPerDistance(String unit) {
    return 'فی $unit خرچ';
  }

  @override
  String get statEfficiency => 'مائلیج';

  @override
  String get dueNextTitle => 'آنے والے کام';

  @override
  String get reminderOilChange => 'آئل چینج';

  @override
  String get reminderService => 'سروس';

  @override
  String get reminderInsurance => 'انشورنس';

  @override
  String get reminderTokenTax => 'ٹوکن ٹیکس';

  @override
  String get reminderRegistration => 'رجسٹریشن';

  @override
  String dueInDistance(String distance) {
    return '$distance میں';
  }

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن میں',
      one: 'کل',
      zero: 'آج',
    );
    return '$_temp0';
  }

  @override
  String get dueOverdue => 'وقت گزر چکا';

  @override
  String get quickFuel => 'ایندھن';

  @override
  String get quickExpense => 'خرچہ';

  @override
  String get quickService => 'سروس';

  @override
  String get quickOdometer => 'میٹر';

  @override
  String get spendingTitle => 'پچھلے 6 مہینے';

  @override
  String get legendFuel => 'ایندھن';

  @override
  String get legendOther => 'دیگر اخراجات';

  @override
  String get recentActivityTitle => 'حالیہ اندراجات';

  @override
  String fuelPriceToday(String fuel, String price) {
    return 'آج $fuel: $price';
  }

  @override
  String get sampleDataBadge => 'نمونہ ڈیٹا';

  @override
  String get emptyDashboardTitle => 'اپنا پہلا ایندھن درج کریں';

  @override
  String get emptyDashboardBody =>
      'دو بار ٹینک فل کرنے کے بعد آپ کا اصل مائلیج اور فی کلومیٹر خرچ نظر آئے گا۔';

  @override
  String get addFuelTitle => 'ایندھن درج کریں';

  @override
  String get fieldAmountPaid => 'ادا کی گئی رقم';

  @override
  String fieldPricePerUnit(String unit) {
    return 'فی $unit قیمت';
  }

  @override
  String get fieldQuantity => 'مقدار';

  @override
  String get fullTankTitle => 'ٹینک فل';

  @override
  String get fullTankBody =>
      'جب ٹینک پورا بھریں تو آن کریں۔ مائلیج دو فل ٹینک کے درمیان نکالا جاتا ہے۔';

  @override
  String get fuelSaved => 'ایندھن کا اندراج محفوظ ہو گیا';

  @override
  String get amountRequired => 'ادا کی گئی رقم درج کریں';

  @override
  String comingSoon(int week) {
    return 'ہفتہ $week میں آ رہا ہے';
  }

  @override
  String get placeholderBody =>
      'یہ اسکرین تیار کی جا رہی ہے۔ آپ کا ڈیٹا اس فون پر محفوظ ہے۔';

  @override
  String get categoryInsurance => 'انشورنس';

  @override
  String get categoryTokenTax => 'ٹوکن ٹیکس';

  @override
  String get categoryRegistration => 'رجسٹریشن';

  @override
  String get categoryChallan => 'چالان';

  @override
  String get categoryToll => 'ایم ٹیگ / ٹول';

  @override
  String get categoryParking => 'پارکنگ';

  @override
  String get categoryRepair => 'مرمت';

  @override
  String get categoryService => 'سروس';

  @override
  String get categoryOther => 'دیگر';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get themeSystem => 'فون کے مطابق';

  @override
  String get themeLight => 'لائٹ';

  @override
  String get themeDark => 'ڈارک';

  @override
  String get settingsDigits => 'ہندسے';

  @override
  String get digitsWestern => 'انگریزی (123)';

  @override
  String get digitsArabicIndic => 'عربی (١٢٣)';

  @override
  String get settingsReduceTransparency => 'شفافیت کم کریں';

  @override
  String get settingsReduceTransparencyBody =>
      'شیشے جیسی سطح کے بجائے ٹھوس سطحیں استعمال کریں۔';

  @override
  String get settingsRegion => 'علاقہ اور اکائیاں';

  @override
  String get calculatedLabel => 'خودکار حساب';

  @override
  String get quantityRequired => 'قیمت یا مقدار درج کریں';

  @override
  String get fieldOdometerOptional => 'میٹر ریڈنگ (اختیاری)';

  @override
  String get noVehicle => 'پہلے گاڑی شامل کریں';

  @override
  String get settingsGallery => 'اجزاء کی گیلری';

  @override
  String get settingsGalleryBody => 'صرف ڈویلپر بلڈ';
}
