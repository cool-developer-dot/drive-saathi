import '../../core/format/app_formatters.dart';

enum FuelField { amount, price, quantity, odometer }

/// Keypad-driven state for Add fuel.
///
/// Amount, price and quantity are linked: amount = price × quantity. The two
/// most recently typed fields are kept as entered and the third is worked
/// out, so a driver who only knows what they paid and today's price gets the
/// litres for free.
class FuelEntry {
  FuelEntry();

  static const _maxIntegerDigits = 7;

  int amountDecimals = 2;

  final Map<FuelField, String> _raw = {for (final f in FuelField.values) f: ''};

  /// Most recently typed linked fields, newest first. Price starts here so a
  /// pre-filled price counts as known.
  final List<FuelField> _recent = [FuelField.amount, FuelField.price];
  final Set<FuelField> _touched = {};

  static const _linked = [
    FuelField.amount,
    FuelField.price,
    FuelField.quantity,
  ];

  String raw(FuelField field) => _raw[field]!;

  bool touched(FuelField field) => _touched.contains(field);

  /// The odometer shows a suggestion (last reading plus the average daily
  /// distance) until the driver types over it.
  bool odometerEstimated = false;

  void setEstimatedOdometer(int whole) {
    if (_touched.contains(FuelField.odometer)) return;
    _raw[FuelField.odometer] = '$whole';
    odometerEstimated = true;
  }

  /// Fills every field from a saved fill-up, as if typed, for editing.
  void load({
    required double amount,
    required double price,
    required double quantity,
    required int odometer,
  }) {
    _raw[FuelField.amount] = _trim(amount.toStringAsFixed(amountDecimals));
    _raw[FuelField.price] = _trim(price.toStringAsFixed(2));
    _raw[FuelField.quantity] = _trim(quantity.toStringAsFixed(2));
    _raw[FuelField.odometer] = '$odometer';
    _touched.addAll(FuelField.values);
    _computed = null;
    odometerEstimated = false;
  }

  double value(FuelField field) => double.tryParse(_raw[field]!) ?? 0;

  /// The linked field currently being worked out from the other two.
  FuelField get derived => _linked.firstWhere(
    (f) => !_recent.contains(f),
    orElse: () => FuelField.quantity,
  );

  /// True when [field] shows a worked-out value rather than a typed one.
  bool isDerived(FuelField field) =>
      field == _computed && _raw[field]!.isNotEmpty;

  /// The field whose current value this class worked out, if any.
  FuelField? _computed;

  int _decimalsFor(FuelField field) => switch (field) {
    FuelField.amount => amountDecimals,
    FuelField.price => 2,
    FuelField.quantity => 2,
    FuelField.odometer => 0,
  };

  void type(FuelField field, String key) {
    // Typing over a worked-out or estimated value replaces it.
    var text = isDerived(field) || _isEstimate(field) ? '' : _raw[field]!;
    final decimals = _decimalsFor(field);

    if (key == '.') {
      if (decimals == 0 || text.contains('.')) return;
      text = text.isEmpty ? '0.' : '$text.';
    } else if (int.tryParse(key) != null) {
      final dot = text.indexOf('.');
      if (dot >= 0) {
        if (text.length - dot - 1 >= decimals) return;
      } else if (text.length >= _maxIntegerDigits) {
        return;
      }
      text = text == '0' ? key : '$text$key';
    } else {
      return;
    }
    _commit(field, text);
  }

  void backspace(FuelField field) {
    final text = _raw[field]!;
    if (text.isEmpty) return;
    _commit(
      field,
      isDerived(field) || _isEstimate(field)
          ? ''
          : text.substring(0, text.length - 1),
    );
  }

  bool _isEstimate(FuelField field) =>
      field == FuelField.odometer && odometerEstimated;

  void clear(FuelField field) => _commit(field, '');

  void clearPrice() {
    _raw[FuelField.price] = '';
    _touched.remove(FuelField.price);
    _recalculate();
  }

  void setPrefilledPrice(int priceMilli) {
    _raw[FuelField.price] = _trim((priceMilli / 1000).toStringAsFixed(2));
    _recalculate();
  }

  void _commit(FuelField field, String text) {
    _raw[field] = text;
    _touched.add(field);
    if (field == FuelField.odometer) odometerEstimated = false;
    if (_computed == field) _computed = null;
    if (_linked.contains(field)) {
      _recent
        ..remove(field)
        ..insert(0, field);
      if (_recent.length > 2) _recent.removeLast();
      _recalculate();
    }
  }

  void _recalculate() {
    final target = derived;
    final amount = value(FuelField.amount);
    final price = value(FuelField.price);
    final quantity = value(FuelField.quantity);
    final double? result = switch (target) {
      FuelField.amount when price > 0 && quantity > 0 => price * quantity,
      FuelField.price when amount > 0 && quantity > 0 => amount / quantity,
      FuelField.quantity when amount > 0 && price > 0 => amount / price,
      _ => null,
    };
    if (_computed != null && _computed != target) _computed = null;
    if (result == null) {
      // Not enough to work it out: clear a stale worked-out value only.
      if (_computed == target) {
        _raw[target] = '';
        _computed = null;
      }
      return;
    }
    _raw[target] = _trim(result.toStringAsFixed(_decimalsFor(target)));
    _computed = target;
  }

  static String _trim(String fixed) {
    if (!fixed.contains('.')) return fixed;
    var s = fixed.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  /// The field as shown: grouped thousands, in the user's digit style.
  String display(FuelField field, AppFormatters f) {
    final text = _raw[field]!;
    if (text.isEmpty) return '';
    final dot = text.indexOf('.');
    final whole = dot < 0 ? text : text.substring(0, dot);
    final fraction = dot < 0 ? '' : text.substring(dot);
    final grouped = field == FuelField.odometer || whole.length <= 3
        ? whole
        : whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return f.digits('$grouped$fraction');
  }
}
