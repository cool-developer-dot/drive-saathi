import 'package:drive_saathi/core/l10n/labels.dart';
import 'package:drive_saathi/domain/country/country_profile.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ur = lookupAppLocalizations(const Locale('ur'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  String name(AppLocalizations l, String country, ExpenseCategory c) =>
      l.expenseCategory(
        c,
        naming: CountryProfile.byCode(country)!.expenseNaming,
      );

  test('Pakistan keeps token tax, challan and M-Tag', () {
    expect(name(en, 'PK', ExpenseCategory.tokenTax), 'Token tax');
    expect(name(en, 'PK', ExpenseCategory.challan), 'Challan');
    expect(name(en, 'PK', ExpenseCategory.toll), 'M-Tag / toll');
    expect(name(ur, 'PK', ExpenseCategory.tokenTax), 'ٹوکن ٹیکس');
    expect(name(ur, 'PK', ExpenseCategory.challan), 'چالان');
  });

  for (final country in ['AE', 'SA', 'GB', 'DE', 'US']) {
    test('$country sees plain names', () {
      expect(name(en, country, ExpenseCategory.tokenTax), 'Road tax');
      expect(name(en, country, ExpenseCategory.challan), 'Traffic fine');
      expect(name(en, country, ExpenseCategory.toll), 'Toll');
      expect(name(ur, country, ExpenseCategory.challan), 'ٹریفک جرمانہ');
      expect(name(ar, country, ExpenseCategory.tokenTax), 'ضريبة الطرق');
      for (final l in [en, ur, ar]) {
        for (final c in ExpenseCategory.values) {
          final text = name(l, country, c);
          expect(text, isNot(contains('M-Tag')));
          expect(text, isNot(contains('ٹوکن')));
          expect(text, isNot(contains('چالان')));
        }
      }
    });
  }

  test('names that do not differ are the same everywhere', () {
    for (final c in [
      ExpenseCategory.parking,
      ExpenseCategory.insurance,
      ExpenseCategory.repair,
    ]) {
      expect(name(en, 'PK', c), name(en, 'GB', c));
    }
  });

  for (final country in ['PK', 'AE', 'SA', 'GB', 'DE', 'US']) {
    test('$country lists every category once, Pakistan names first', () {
      final list = CountryProfile.byCode(country)!.expenseCategories;
      expect(list.toSet(), ExpenseCategory.values.toSet());
      expect(list, hasLength(ExpenseCategory.values.length));
      if (country == 'PK') {
        expect(list.take(3), [
          ExpenseCategory.tokenTax,
          ExpenseCategory.challan,
          ExpenseCategory.toll,
        ]);
      }
    });
  }

  test('the yearly tax reminder fits the country', () {
    expect(CountryProfile.byCode('PK')!.annualTax, ReminderKind.tokenTax);
    for (final country in ['AE', 'SA', 'GB', 'DE', 'US']) {
      expect(
        CountryProfile.byCode(country)!.annualTax,
        isNot(ReminderKind.tokenTax),
        reason: country,
      );
    }
  });
}
