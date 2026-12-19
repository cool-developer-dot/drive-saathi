import '../../core/format/app_formatters.dart';
import '../../core/widgets/numeric_keypad.dart';

/// One number typed on the keypad, such as an amount or an odometer.
class NumberInput {
  NumberInput({this.decimals = 0, this.maxIntegerDigits = 7});

  int decimals;
  final int maxIntegerDigits;
  String _raw = '';

  /// A suggested value, shown until the driver types over it.
  bool estimated = false;

  String get raw => _raw;
  bool get isEmpty => _raw.isEmpty;
  double get value => double.tryParse(_raw) ?? 0;

  void key(String key) {
    if (key == NumericKeypad.backspace) {
      backspace();
    } else {
      type(key);
    }
  }

  void type(String key) {
    var text = estimated ? '' : _raw;
    if (key == '.') {
      if (decimals == 0 || text.contains('.')) return;
      text = text.isEmpty ? '0.' : '$text.';
    } else if (int.tryParse(key) != null) {
      final dot = text.indexOf('.');
      if (dot >= 0) {
        if (text.length - dot - 1 >= decimals) return;
      } else if (text.length >= maxIntegerDigits) {
        return;
      }
      text = text == '0' ? key : '$text$key';
    } else {
      return;
    }
    estimated = false;
    _raw = text;
  }

  void backspace() {
    if (_raw.isEmpty) return;
    _raw = estimated ? '' : _raw.substring(0, _raw.length - 1);
    estimated = false;
  }

  void clear() {
    _raw = '';
    estimated = false;
  }

  /// Shows [value] as if typed, or as a suggestion with [estimate].
  void set(double? value, {bool estimate = false}) {
    if (value == null) {
      clear();
      return;
    }
    var text = value.toStringAsFixed(decimals);
    if (text.contains('.')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      if (text.endsWith('.')) text = text.substring(0, text.length - 1);
    }
    _raw = text;
    estimated = estimate;
  }

  /// As shown: grouped thousands unless [group] is off, in the user's digits.
  String display(AppFormatters f, {bool group = true}) {
    if (_raw.isEmpty) return '';
    final dot = _raw.indexOf('.');
    final whole = dot < 0 ? _raw : _raw.substring(0, dot);
    final fraction = dot < 0 ? '' : _raw.substring(dot);
    final grouped = !group || whole.length <= 3
        ? whole
        : whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return f.digits('$grouped$fraction');
  }
}
