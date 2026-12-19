// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'DriveSaathi';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navHistory => 'السجل';

  @override
  String get navReports => 'التقارير';

  @override
  String get navReminders => 'التذكيرات';

  @override
  String get navVehicles => 'المركبات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get quickLogTitle => 'تسجيل سريع';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionChange => 'تغيير';

  @override
  String get actionStart => 'ابدأ';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionSeeAll => 'عرض الكل';

  @override
  String get actionClose => 'إغلاق';

  @override
  String stepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onboardingLanguageTitle => 'اختر لغتك';

  @override
  String get onboardingLanguageBody => 'يمكنك تغييرها في أي وقت من الإعدادات.';

  @override
  String get onboardingRegionTitle => 'أكّد منطقتك';

  @override
  String get onboardingRegionAskTitle => 'أين تقود؟';

  @override
  String get regionSourceSim => 'تم التعرّف عليه من شريحة SIM';

  @override
  String get regionSourceNetwork => 'تم التعرّف عليه من شبكة الجوال';

  @override
  String get regionSourceRoaming => 'شريحتك وشبكتك من بلدين مختلفين.';

  @override
  String get regionSourceTimeZone => 'هذا تخمين، يُرجى التأكد منه.';

  @override
  String get regionSourceUnknown => 'يحدد ذلك عملتك والوحدات.';

  @override
  String get fieldCountry => 'البلد';

  @override
  String get countryPlaceholder => 'اختر بلدك';

  @override
  String get fieldCurrency => 'العملة';

  @override
  String get fieldDistanceUnit => 'المسافة';

  @override
  String get fieldEfficiencyUnit => 'عرض استهلاك الوقود';

  @override
  String get unitKilometres => 'كيلومتر';

  @override
  String get unitMiles => 'ميل';

  @override
  String get onboardingVehicleTitle => 'أضف مركبتك الأولى';

  @override
  String get onboardingVehicleBody =>
      'تبدأ التكاليف والتذكيرات من هنا. يمكنك إضافة المزيد لاحقًا.';

  @override
  String get vehicleTypeCar => 'سيارة';

  @override
  String get vehicleTypeBike => 'دراجة نارية';

  @override
  String get vehicleTypeEv => 'كهربائية';

  @override
  String get defaultVehicleNameCar => 'سيارتي';

  @override
  String get defaultVehicleNameBike => 'دراجتي';

  @override
  String get defaultVehicleNameEv => 'سيارتي الكهربائية';

  @override
  String get fieldVehicleName => 'الاسم';

  @override
  String get fieldVehicleNameHint => 'مثلًا تويوتا كامري';

  @override
  String get fieldPlate => 'رقم اللوحة (اختياري)';

  @override
  String get fieldFuelType => 'الوقود';

  @override
  String get fieldOdometer => 'قراءة العداد';

  @override
  String get fieldOdometerHint => 'الرقم الظاهر على العداد الآن';

  @override
  String get suggestedRemindersTitle => 'فعّل التذكيرات المقترحة';

  @override
  String get suggestedRemindersBody =>
      'تغيير الزيت والتأمين ورسوم المركبة، مع تنبيه قبل موعدها.';

  @override
  String get fuelPetrol => 'بنزين';

  @override
  String get fuelDiesel => 'ديزل';

  @override
  String get fuelCng => 'غاز CNG';

  @override
  String get fuelLpg => 'غاز LPG';

  @override
  String get fuelElectric => 'كهرباء';

  @override
  String get unitLitreShort => 'لتر';

  @override
  String get unitKgShort => 'كغ';

  @override
  String get unitKwhShort => 'ك.و.س';

  @override
  String get unitKmShort => 'كم';

  @override
  String get unitMiShort => 'ميل';

  @override
  String get dashboardSpentThisMonth => 'إنفاق هذا الشهر';

  @override
  String dashboardVsLastMonth(String change) {
    return '$change مقارنة بالشهر الماضي';
  }

  @override
  String statCostPerDistance(String unit) {
    return 'التكلفة لكل $unit';
  }

  @override
  String get statEfficiency => 'الاستهلاك';

  @override
  String get dueNextTitle => 'المستحق قريبًا';

  @override
  String get reminderOilChange => 'تغيير الزيت';

  @override
  String get reminderService => 'الصيانة الدورية';

  @override
  String get reminderInsurance => 'التأمين';

  @override
  String get reminderTokenTax => 'رسوم المركبة';

  @override
  String get reminderRegistration => 'تجديد التسجيل';

  @override
  String dueInDistance(String distance) {
    return 'بعد $distance';
  }

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يومًا',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get dueOverdue => 'متأخر';

  @override
  String get quickFuel => 'وقود';

  @override
  String get quickExpense => 'مصروف';

  @override
  String get quickService => 'صيانة';

  @override
  String get quickOdometer => 'العداد';

  @override
  String get spendingTitle => 'آخر 6 أشهر';

  @override
  String get legendFuel => 'الوقود';

  @override
  String get legendOther => 'تكاليف أخرى';

  @override
  String get recentActivityTitle => 'النشاط الأخير';

  @override
  String fuelPriceToday(String fuel, String price) {
    return 'سعر $fuel اليوم: $price';
  }

  @override
  String get sampleDataBadge => 'بيانات تجريبية';

  @override
  String get emptyDashboardTitle => 'سجّل أول تعبئة';

  @override
  String get emptyDashboardBody =>
      'يظهر استهلاكك الفعلي وتكلفة الكيلومتر بعد تعبئتين كاملتين.';

  @override
  String get addFuelTitle => 'إضافة وقود';

  @override
  String get fieldAmountPaid => 'المبلغ المدفوع';

  @override
  String fieldPricePerUnit(String unit) {
    return 'السعر لكل $unit';
  }

  @override
  String get fieldQuantity => 'الكمية';

  @override
  String get fullTankTitle => 'تعبئة كاملة';

  @override
  String get fullTankBody =>
      'فعّلها عند ملء الخزان بالكامل. يُحسب الاستهلاك بين تعبئتين كاملتين.';

  @override
  String get fuelSaved => 'تم حفظ التعبئة';

  @override
  String get amountRequired => 'أدخل المبلغ المدفوع';

  @override
  String comingSoon(int week) {
    return 'قادم في الأسبوع $week';
  }

  @override
  String get placeholderBody =>
      'هذه الشاشة قيد الإنشاء. بياناتك محفوظة على هذا الهاتف.';

  @override
  String get categoryInsurance => 'التأمين';

  @override
  String get categoryTokenTax => 'رسوم المركبة';

  @override
  String get categoryRegistration => 'التسجيل';

  @override
  String get categoryChallan => 'مخالفة مرورية';

  @override
  String get categoryToll => 'رسوم الطرق';

  @override
  String get categoryParking => 'مواقف';

  @override
  String get categoryRepair => 'إصلاح';

  @override
  String get categoryService => 'صيانة';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'حسب الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsDigits => 'الأرقام';

  @override
  String get digitsWestern => 'غربية (123)';

  @override
  String get digitsArabicIndic => 'عربية (١٢٣)';

  @override
  String get settingsReduceTransparency => 'تقليل الشفافية';

  @override
  String get settingsReduceTransparencyBody =>
      'استخدم أسطحًا صلبة بدل الزجاج المصنفر.';

  @override
  String get settingsRegion => 'المنطقة والوحدات';

  @override
  String get calculatedLabel => 'محسوبة تلقائيًا';

  @override
  String get quantityRequired => 'أدخل السعر أو الكمية';

  @override
  String get fieldOdometerOptional => 'قراءة العداد (اختياري)';

  @override
  String get noVehicle => 'أضف مركبة أولًا';

  @override
  String get settingsGallery => 'معرض المكوّنات';

  @override
  String get settingsGalleryBody => 'في نسخة المطوّر فقط';
}
