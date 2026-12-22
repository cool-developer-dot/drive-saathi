import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/units.dart';
import '../format/app_formatters.dart';

/// The date picker's words in Urdu and Arabic. Flutter's own have English
/// day letters in Urdu, mix two kinds of digits in Arabic, and cannot read a
/// date typed in Arabic.
class CalendarWordsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const CalendarWordsDelegate(this.digits);

  final DigitStyle digits;

  @override
  bool isSupported(Locale locale) => locale.languageCode != 'en';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    initializeDateFormatting();
    final language = locale.languageCode;
    final arabicDigits = digits == DigitStyle.arabicIndic;
    DateFormat date(DateFormat format) =>
        format..useNativeDigits = arabicDigits;
    final numbers = arabicDigits ? 'ar_EG' : 'en';
    final create = language == 'ur' ? _Urdu.new : _Arabic.new;
    return SynchronousFuture(
      create(
        fullYearFormat: date(DateFormat.y(language)),
        compactDateFormat: date(DateFormat('d/M/y', language)),
        shortDateFormat: date(DateFormat.yMMMd(language)),
        mediumDateFormat: date(DateFormat.MMMEd(language)),
        longDateFormat: date(DateFormat.yMMMMEEEEd(language)),
        yearMonthFormat: date(DateFormat.yMMMM(language)),
        shortMonthDayFormat: date(DateFormat.MMMd(language)),
        decimalFormat: NumberFormat.decimalPattern(numbers),
        twoDigitZeroPaddedFormat: NumberFormat('00', numbers),
      ),
    );
  }

  @override
  bool shouldReload(CalendarWordsDelegate old) => old.digits != digits;
}

/// Reads "21/12/2026" typed with any keyboard's digits.
mixin _TypedDates on GlobalMaterialLocalizations {
  static final _dayMonthYear = RegExp(r'^\D*(\d{1,2})\D+(\d{1,2})\D+(\d{4})$');

  @override
  DateTime? parseCompactDate(String? inputString) {
    final match = _dayMonthYear.firstMatch(
      AppFormatters.normalizeDigits(inputString ?? ''),
    );
    if (match == null) return null;
    final [day, month, year] = [
      1,
      2,
      3,
    ].map((i) => int.parse(match[i]!)).toList();
    final date = DateTime(year, month, day);
    // DateTime turns 31 April into 1 May; that is a typing mistake here.
    return date.month == month && date.day == day ? date : null;
  }
}

class _Urdu extends MaterialLocalizationUr with _TypedDates {
  const _Urdu({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });

  /// Sunday first: اتوار، پیر، منگل، بدھ، جمعرات، جمعہ، ہفتہ.
  @override
  List<String> get narrowWeekdays => const [
    'ا', 'پ', 'م', 'ب', 'ج', 'ج', 'ہ', //
  ];
}

class _Arabic extends MaterialLocalizationAr with _TypedDates {
  const _Arabic({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });
}
