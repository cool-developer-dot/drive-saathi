import 'package:drive_saathi/core/format/app_formatters.dart';
import 'package:drive_saathi/domain/country/currency.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:flutter_test/flutter_test.dart';

AppFormatters _formatters({
  String language = 'en',
  String currency = 'PKR',
  DistanceUnit distance = DistanceUnit.km,
  EfficiencyUnit efficiency = EfficiencyUnit.kmPerLitre,
  DigitStyle digits = DigitStyle.western,
}) {
  return AppFormatters(
    languageCode: language,
    currency: CurrencyInfo.of(currency),
    distanceUnit: distance,
    efficiencyUnit: efficiency,
    digitStyle: digits,
  );
}

void main() {
  test('Arabic digits change numbers, never the end of a sentence', () {
    final f = _formatters(language: 'ar', digits: DigitStyle.arabicIndic);
    expect(f.digits('قبل 7 أيام.'), 'قبل ٧ أيام.');
    expect(f.digits('1,234.5'), '١٬٢٣٤٫٥');
    expect(f.digits('12.'), '١٢٫');
    expect(f.digits('a, b.'), 'a, b.');
  });

  test('rupees show without decimals', () {
    expect(_formatters().money(1845000), 'Rs\u00A018,450');
  });

  test('three-decimal currencies keep their fils', () {
    expect(_formatters(currency: 'KWD').money(12345), 'KWD\u00A012.345');
  });

  test('Arabic-Indic digits replace digits and separators', () {
    final f = _formatters(digits: DigitStyle.arabicIndic);
    expect(f.number(1234.5, decimals: 1), '١٬٢٣٤٫٥');
  });

  test('percent change carries a sign', () {
    final f = _formatters();
    expect(f.percentChange(0.08), '+8%');
    expect(f.percentChange(-0.05), '−5%');
    expect(f.percentChange(0), '0%');
  });

  test('efficiency converts into the chosen unit', () {
    expect(_formatters().efficiency(13.8), '13.8\u00A0km/L');
    expect(
      _formatters(efficiency: EfficiencyUnit.litresPer100Km).efficiency(13.8),
      '7.2\u00A0L/100 km',
    );
    expect(
      _formatters(
        distance: DistanceUnit.mi,
        efficiency: EfficiencyUnit.mpgUk,
      ).efficiency(13.8),
      '39.0\u00A0MPG (UK)',
    );
  });

  test('distances follow the distance unit', () {
    expect(_formatters().distance(320000, unitLabel: 'km'), '320\u00A0km');
    expect(
      _formatters(distance: DistanceUnit.mi).distance(320000, unitLabel: 'mi'),
      '199\u00A0mi',
    );
  });

  test('typed Arabic and Urdu digits are read as numbers', () {
    expect(AppFormatters.normalizeDigits('١٢٣٫٥'), '123.5');
    expect(AppFormatters.normalizeDigits('۱۲,۳۴۵'), '12345');
    expect(AppFormatters.normalizeDigits(' 42 '), '42');
  });

  test('Latin-symbol values stay left-to-right inside Urdu and Arabic', () {
    const lri = '\u2066';
    const pdi = '\u2069';
    final ur = _formatters(language: 'ur');
    expect(ur.efficiency(13.8), '${lri}13.8\u00A0km/L$pdi');
    expect(ur.percentChange(0.08), '$lri+8%$pdi');
    expect(ur.money(1845000), '${lri}Rs\u00A018,450$pdi');
    expect(ur.unitPrice(272890, 'L'), '${lri}Rs\u00A0272.89/L$pdi');
    expect(ur.currencyLabel(CurrencyInfo.of('USD')), '${lri}USD · \$$pdi');
    expect(ur.currencyLabel(CurrencyInfo.of('AED')), '${lri}AED$pdi');
    // English needs no marks.
    expect(_formatters().unitPrice(272890, 'L'), 'Rs\u00A0272.89/L');
  });
}
