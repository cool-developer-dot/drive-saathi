/// A currency the app can record amounts in.
///
/// Amounts are stored as integers in minor units ([minorDigits] is the ISO
/// 4217 exponent), so 1,845 rupees is stored as 184500.
class CurrencyInfo {
  const CurrencyInfo(
    this.code,
    this.symbol, {
    this.minorDigits = 2,
    this.displayDecimals = 2,
  });

  final String code;
  final String symbol;
  final int minorDigits;
  final int displayDecimals;

  int get minorPerMajor {
    var factor = 1;
    for (var i = 0; i < minorDigits; i++) {
      factor *= 10;
    }
    return factor;
  }

  double toMajor(int minor) => minor / minorPerMajor;

  int toMinor(double major) => (major * minorPerMajor).round();

  static const List<CurrencyInfo> all = [
    CurrencyInfo('PKR', 'Rs', displayDecimals: 0),
    CurrencyInfo('AED', 'AED'),
    CurrencyInfo('SAR', 'SAR'),
    CurrencyInfo('QAR', 'QAR'),
    CurrencyInfo('KWD', 'KWD', minorDigits: 3, displayDecimals: 3),
    CurrencyInfo('OMR', 'OMR', minorDigits: 3, displayDecimals: 3),
    CurrencyInfo('BHD', 'BHD', minorDigits: 3, displayDecimals: 3),
    CurrencyInfo('GBP', '£'),
    CurrencyInfo('EUR', '€'),
    CurrencyInfo('USD', r'$'),
    CurrencyInfo('CAD', r'CA$'),
    CurrencyInfo('AUD', r'A$'),
  ];

  static CurrencyInfo of(String? code) =>
      all.where((c) => c.code == code).firstOrNull ?? all.first;
}
