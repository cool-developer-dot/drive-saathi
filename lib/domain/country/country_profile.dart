import '../enums.dart';
import '../units.dart';

/// Regional defaults applied during onboarding. Every value can be changed by
/// the user; this table only decides what is pre-filled.
class CountryProfile {
  const CountryProfile({
    required this.code,
    required this.currencyCode,
    required this.distanceUnit,
    required this.efficiencyUnit,
    required this.fuelTypes,
    required this.annualTax,
  });

  /// ISO 3166-1 alpha-2 code, upper case.
  final String code;
  final String currencyCode;
  final DistanceUnit distanceUnit;
  final EfficiencyUnit efficiencyUnit;
  final List<FuelType> fuelTypes;

  /// The yearly vehicle tax reminder that fits this country.
  final ReminderKind annualTax;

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
      currencyCode: 'PKR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: FuelType.values,
      annualTax: ReminderKind.tokenTax,
    ),
    CountryProfile(
      code: 'AE',
      currencyCode: 'AED',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'SA',
      currencyCode: 'SAR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'QA',
      currencyCode: 'QAR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'KW',
      currencyCode: 'KWD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'OM',
      currencyCode: 'OMR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'BH',
      currencyCode: 'BHD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      fuelTypes: _gulfFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'GB',
      currencyCode: 'GBP',
      distanceUnit: DistanceUnit.mi,
      efficiencyUnit: EfficiencyUnit.mpgUk,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'US',
      currencyCode: 'USD',
      distanceUnit: DistanceUnit.mi,
      efficiencyUnit: EfficiencyUnit.mpgUs,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'CA',
      currencyCode: 'CAD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'AU',
      currencyCode: 'AUD',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'DE',
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'FR',
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'IT',
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'ES',
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'NL',
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
    CountryProfile(
      code: 'IE',
      currencyCode: 'EUR',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      fuelTypes: _westFuels,
      annualTax: ReminderKind.registration,
    ),
  ];
}

extension CountryPrivacy on CountryProfile {
  /// The EU and EEA, the UK and Switzerland, where statistics need a yes.
  /// Only the countries the app lists.
  bool get asksBeforeStatistics =>
      const {'GB', 'DE', 'FR', 'IT', 'ES', 'NL', 'IE'}.contains(code);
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
