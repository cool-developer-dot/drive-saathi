import '../enums.dart';
import '../units.dart';

/// Regional defaults applied during onboarding. Every value can be changed by
/// the user; this table only decides what is pre-filled.
class CountryProfile {
  const CountryProfile({
    required this.code,
    required this.names,
    required this.currencyCode,
    required this.distanceUnit,
    required this.efficiencyUnit,
    required this.fuelTypes,
    required this.annualTax,
  });

  /// ISO 3166-1 alpha-2 code, upper case.
  final String code;

  /// Country name keyed by app language code (en, ur, ar).
  final Map<String, String> names;
  final String currencyCode;
  final DistanceUnit distanceUnit;
  final EfficiencyUnit efficiencyUnit;
  final List<FuelType> fuelTypes;

  /// The yearly vehicle tax reminder that fits this country.
  final ReminderKind annualTax;

  String nameFor(String languageCode) => names[languageCode] ?? names['en']!;

  static CountryProfile? byCode(String? code) {
    if (code == null || code.isEmpty) return null;
    final upper = code.toUpperCase();
    return all.where((c) => c.code == upper).firstOrNull;
  }

  /// Used when nothing about the phone tells us the country.
  static CountryProfile get fallback => all.first;

  static const _gulfFuels = [
    FuelType.petrol,
    FuelType.diesel,
    FuelType.electric,
  ];
  static const _westFuels = [
    FuelType.petrol,
    FuelType.diesel,
    FuelType.lpg,
    FuelType.electric,
  ];

  static const List<CountryProfile> all = [
    CountryProfile(
      code: 'PK',
      names: {'en': 'Pakistan', 'ur': 'پاکستان', 'ar': 'باكستان'},
      currencyCode: 'PKR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: FuelType.values,
      annualTax: ReminderKind.tokenTax,
    ),
    CountryProfile(
      code: 'AE',
      names: {
        'en': 'United Arab Emirates',
        'ur': 'متحدہ عرب امارات',
        'ar': 'الإمارات العربية المتحدة',
      },
      currencyCode: 'AED',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'SA',
      names: {
        'en': 'Saudi Arabia',
        'ur': 'سعودی عرب',
        'ar': 'المملكة العربية السعودية',
      },
      currencyCode: 'SAR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'QA',
      names: {'en': 'Qatar', 'ur': 'قطر', 'ar': 'قطر'},
      currencyCode: 'QAR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'KW',
      names: {'en': 'Kuwait', 'ur': 'کویت', 'ar': 'الكويت'},
      currencyCode: 'KWD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'OM',
      names: {'en': 'Oman', 'ur': 'عمان', 'ar': 'عُمان'},
      currencyCode: 'OMR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'BH',
      names: {'en': 'Bahrain', 'ur': 'بحرین', 'ar': 'البحرين'},
      currencyCode: 'BHD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'GB',
      names: {'en': 'United Kingdom', 'ur': 'برطانیہ', 'ar': 'المملكة المتحدة'},
      currencyCode: 'GBP',
      distanceUnit: DistanceUnit.mi,
      efficiencyUnit: EfficiencyUnit.mpgUk,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'US',
      names: {'en': 'United States', 'ur': 'امریکہ', 'ar': 'الولايات المتحدة'},
      currencyCode: 'USD',
      distanceUnit: DistanceUnit.mi,
      efficiencyUnit: EfficiencyUnit.mpgUs,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'CA',
      names: {'en': 'Canada', 'ur': 'کینیڈا', 'ar': 'كندا'},
      currencyCode: 'CAD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'AU',
      names: {'en': 'Australia', 'ur': 'آسٹریلیا', 'ar': 'أستراليا'},
      currencyCode: 'AUD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'DE',
      names: {'en': 'Germany', 'ur': 'جرمنی', 'ar': 'ألمانيا'},
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'FR',
      names: {'en': 'France', 'ur': 'فرانس', 'ar': 'فرنسا'},
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'IT',
      names: {'en': 'Italy', 'ur': 'اٹلی', 'ar': 'إيطاليا'},
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'ES',
      names: {'en': 'Spain', 'ur': 'اسپین', 'ar': 'إسبانيا'},
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'NL',
      names: {'en': 'Netherlands', 'ur': 'نیدرلینڈز', 'ar': 'هولندا'},
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'IE',
      names: {'en': 'Ireland', 'ur': 'آئرلینڈ', 'ar': 'أيرلندا'},
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
  ];
}

/// Which words fit three everyday costs. Pakistani drivers say token tax,
/// challan and M-Tag; elsewhere the plain names road tax, traffic fine and
/// toll fit better.
enum ExpenseNaming { pakistan, plain }

extension CountryExpenses on CountryProfile {
  ExpenseNaming get expenseNaming =>
      code == 'PK' ? ExpenseNaming.pakistan : ExpenseNaming.plain;

  /// Expense chips in the order drivers in this country use them most.
  List<ExpenseCategory> get expenseCategories => switch (expenseNaming) {
    ExpenseNaming.pakistan => const [
      ExpenseCategory.tokenTax,
      ExpenseCategory.challan,
      ExpenseCategory.toll,
      ExpenseCategory.parking,
      ExpenseCategory.repair,
      ExpenseCategory.insurance,
      ExpenseCategory.service,
      ExpenseCategory.registration,
      ExpenseCategory.other,
    ],
    ExpenseNaming.plain => const [
      ExpenseCategory.parking,
      ExpenseCategory.toll,
      ExpenseCategory.repair,
      ExpenseCategory.insurance,
      ExpenseCategory.registration,
      ExpenseCategory.tokenTax,
      ExpenseCategory.challan,
      ExpenseCategory.service,
      ExpenseCategory.other,
    ],
  };
}
