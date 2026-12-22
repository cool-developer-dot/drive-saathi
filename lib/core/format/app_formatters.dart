import 'package:intl/intl.dart';

import '../../domain/country/currency.dart';
import '../../domain/enums.dart';
import '../../domain/units.dart';

/// Formats money, distances and efficiency for display.
///
/// Numbers are always laid out with Western grouping, then optionally
/// re-written with Arabic-Indic digits, so Urdu defaults to 123 and Arabic
/// users can pick ١٢٣.
class AppFormatters {
  const AppFormatters({
    required this.languageCode,
    required this.currency,
    required this.distanceUnit,
    required this.efficiencyUnit,
    required this.digitStyle,
  });

  final String languageCode;
  final CurrencyInfo currency;
  final DistanceUnit distanceUnit;
  final EfficiencyUnit efficiencyUnit;
  final DigitStyle digitStyle;

  static const _arabicIndic = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  bool get isRtl => languageCode == 'ur' || languageCode == 'ar';

  /// Keeps a value with Latin symbols ("Rs 14.2", "13.8 km/L", "+8%") in
  /// left-to-right order inside Urdu or Arabic text, using Unicode isolates.
  String ltr(String text) => isRtl ? '\u2066$text\u2069' : text;

  /// "USD · $" as one left-to-right unit, so a neutral symbol such as "$"
  /// is not moved to the other end in Urdu and Arabic.
  /// "USD · \$", or just "AED" where the symbol is the code itself.
  String currencyLabel(CurrencyInfo c) =>
      ltr(c.symbol == c.code ? c.code : '${c.code} · ${c.symbol}');

  /// A dot or comma inside a number, not at the end of a sentence. A lone
  /// "12." is a number still being typed.
  static final _separator = RegExp(r'(?<=\d)[.,](?=\d)|(?<=^\d+)\.$');

  /// [text] with its numbers in the user's digits.
  String digits(String text) {
    if (digitStyle == DigitStyle.western) return text;
    final separated = text.replaceAllMapped(
      _separator,
      (m) => m[0] == '.' ? '٫' : '٬',
    );
    final buffer = StringBuffer();
    for (final rune in separated.runes) {
      final char = String.fromCharCode(rune);
      final digit = int.tryParse(char);
      if (digit != null) {
        buffer.write(_arabicIndic[digit]);
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  String number(num value, {int decimals = 0}) {
    final format = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: decimals,
    );
    return digits(format.format(value));
  }

  /// The same formatting with another currency, for an entry saved in it.
  AppFormatters withCurrency(CurrencyInfo other) => other.code == currency.code
      ? this
      : AppFormatters(
          languageCode: languageCode,
          currency: other,
          distanceUnit: distanceUnit,
          efficiencyUnit: efficiencyUnit,
          digitStyle: digitStyle,
        );

  /// [minor] is in the currency's minor units, e.g. paisa for PKR.
  String money(int minor) => moneyMajor(currency.toMajor(minor));

  String moneyMajor(double major, {int? decimals}) =>
      ltr(_money(major, decimals));

  /// "Rs 272.89/L": a price per unit of fuel.
  String unitPrice(int priceMilli, String unitLabel) =>
      ltr('${_money(priceMilli / 1000, 2)}/$unitLabel');

  String _money(double major, int? decimals) {
    final format = NumberFormat.currency(
      locale: 'en',
      symbol: '${currency.symbol}\u00A0',
      decimalDigits: decimals ?? currency.displayDecimals,
    );
    return digits(format.format(major));
  }

  /// Converts metres into the user's distance unit, as a plain number.
  double distanceValue(int metres) =>
      UnitConversions.kmToDisplay(metres / 1000, distanceUnit);

  String distance(int metres, {required String unitLabel}) =>
      '${number(distanceValue(metres).round())}\u00A0$unitLabel';

  String efficiency(double kmPerLitre) {
    final value = UnitConversions.efficiencyToDisplay(
      kmPerLitre,
      efficiencyUnit,
    );
    return ltr(
      '${number(value, decimals: 1)}\u00A0${efficiencyLabel(efficiencyUnit)}',
    );
  }

  /// Mileage for any fuel. [kmPerUnit] is km per litre, kg or kWh; litres
  /// follow the chosen unit (km/L, L/100 km or MPG), while CNG and electric
  /// use km or miles per kg or kWh, or kg/kWh per 100 km.
  String efficiencyFor(double kmPerUnit, EnergyUnit unit) => ltr(
    // A number and its unit stay on one line.
    '${number(efficiencyValue(kmPerUnit, unit), decimals: 1)}\u00A0'
    '${efficiencyUnitLabel(unit)}',
  );

  /// [efficiencyFor] as a plain number, for charts.
  double efficiencyValue(double kmPerUnit, EnergyUnit unit) {
    if (unit == EnergyUnit.litre) {
      return UnitConversions.efficiencyToDisplay(kmPerUnit, efficiencyUnit);
    }
    if (distanceUnit == DistanceUnit.mi) {
      return kmPerUnit / UnitConversions.kmPerMile;
    }
    if (efficiencyUnit == EfficiencyUnit.litresPer100Km) {
      return kmPerUnit == 0 ? 0 : 100 / kmPerUnit;
    }
    return kmPerUnit;
  }

  /// The unit [efficiencyFor] shows, such as "km/L" or "mi/kWh".
  String efficiencyUnitLabel(EnergyUnit unit) {
    if (unit == EnergyUnit.litre) return efficiencyLabel(efficiencyUnit);
    final per = unit == EnergyUnit.kilogram ? 'kg' : 'kWh';
    if (distanceUnit == DistanceUnit.mi) return 'mi/$per';
    if (efficiencyUnit == EfficiencyUnit.litresPer100Km) return '$per/100 km';
    return 'km/$per';
  }

  /// Cost per km (or per mile) in major units, from minor units per km.
  double costPerDistanceValue(double minorPerKm) =>
      minorPerKm / currency.minorPerMajor / distanceValue(1000);

  /// "Rs 34.6": cost per km or mile; small values need decimals.
  String costPerDistance(double minorPerKm) => moneyMajor(
    costPerDistanceValue(minorPerKm),
    decimals: currency.displayDecimals == 0 ? 1 : 2,
  );

  String percentChange(double ratio) {
    final percent = (ratio * 100).round();
    final sign = percent > 0 ? '+' : (percent < 0 ? '−' : '');
    return ltr('$sign${number(percent.abs())}%');
  }

  /// Dates use Western digits from intl, then the user's digit style, so the
  /// "Digits" setting is honoured even where the locale defaults differ.
  DateFormat _date(DateFormat format) => format..useNativeDigits = false;

  String shortMonth(DateTime date) =>
      digits(_date(DateFormat.MMM(languageCode)).format(date));

  String fullDate(DateTime date) =>
      digits(_date(DateFormat.yMMMd(languageCode)).format(date));

  String monthYear(DateTime date) =>
      digits(_date(DateFormat.yMMMM(languageCode)).format(date));

  String dayMonth(DateTime date) =>
      digits(_date(DateFormat.MMMd(languageCode)).format(date));

  /// "Dec 21, 2026, 10:05 AM", with the time in one piece.
  String dateTime(DateTime date) {
    // Urdu data in intl has "a" and "p" for AM and PM.
    final language = languageCode == 'ur' ? 'en' : languageCode;
    final time = _date(DateFormat.jm(language)).format(date);
    return '${fullDate(date)}${isRtl ? '،' : ','} \u2068${digits(time)}\u2069';
  }

  /// Turns typed Arabic-Indic (٠–٩) and Urdu/Persian (۰–۹) digits into ASCII
  /// and drops grouping, so `double.tryParse` can read any keyboard's input.
  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final unit in input.codeUnits) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.writeCharCode(0x30 + unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.writeCharCode(0x30 + unit - 0x06F0);
      } else if (unit == 0x066B) {
        buffer.write('.');
      } else if (unit == 0x2C || unit == 0x066C) {
        continue;
      } else {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString().trim();
  }

  static String efficiencyLabel(EfficiencyUnit unit) => switch (unit) {
    EfficiencyUnit.kmPerLitre => 'km/L',
    EfficiencyUnit.litresPer100Km => 'L/100 km',
    EfficiencyUnit.mpgUs => 'MPG (US)',
    EfficiencyUnit.mpgUk => 'MPG (UK)',
  };
}
