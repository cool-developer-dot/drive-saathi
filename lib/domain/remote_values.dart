import 'dart:convert';

import 'enums.dart';

/// The official price of one fuel in one country.
class FuelPrice {
  const FuelPrice({
    required this.priceMilli,
    required this.currency,
    required this.since,
  });

  /// Thousandths of the major unit per litre, kg or kWh, as in a fuel log.
  final int priceMilli;
  final String currency;

  /// The day it last changed: midnight UTC, only the calendar day counts.
  final DateTime since;

  @override
  bool operator ==(Object other) =>
      other is FuelPrice &&
      other.priceMilli == priceMilli &&
      other.currency == currency &&
      other.since == since;

  @override
  int get hashCode => Object.hash(priceMilli, currency, since);
}

/// Where a banner may appear. Never above or inside the dashboard's numbers,
/// and never on a form or right after a log is saved.
enum AdPlace { dashboard, history, vehicles, reminders }

/// Values that can change without a new version of the app: fuel prices and
/// where ads show. They come from the internet, so each one is checked, and
/// anything odd is left out instead of shown to a driver.
class RemoteValues {
  const RemoteValues({
    this.prices = const {},
    this.placesOff = const {},
    this.freeVehicles = minFreeVehicles,
  });

  /// By country, then fuel.
  final Map<String, Map<FuelType, FuelPrice>> prices;

  /// Places switched off for now.
  final Set<AdPlace> placesOff;

  /// Vehicles that never need an ad or Pro.
  final int freeVehicles;

  /// Promised to every driver: this can go up, never down.
  static const minFreeVehicles = 3;
  static const _maxFreeVehicles = 50;

  static const none = RemoteValues();

  static const fuelPricesKey = 'fuel_prices';
  static const adsKey = 'ads';

  FuelPrice? priceOf(String? country, FuelType fuel) => prices[country]?[fuel];

  factory RemoteValues.parse(Map<String, String> values) {
    final ads = _object(values[adsKey]);
    final free = ads['free_vehicles'];
    return RemoteValues(
      prices: _prices(_object(values[fuelPricesKey])),
      placesOff: {
        for (final place in AdPlace.values)
          if (ads[place.name] == false) place,
      },
      freeVehicles: free is int && free > minFreeVehicles
          ? free.clamp(minFreeVehicles, _maxFreeVehicles)
          : minFreeVehicles,
    );
  }

  static Map<String, Map<FuelType, FuelPrice>> _prices(
    Map<String, dynamic> json,
  ) {
    final result = <String, Map<FuelType, FuelPrice>>{};
    json.forEach((country, value) {
      if (value is! Map<String, dynamic>) return;
      final currency = value['currency'];
      if (currency is! String || currency.length != 3) return;
      final fuels = <FuelType, FuelPrice>{};
      for (final fuel in FuelType.values) {
        final entry = value[fuel.name];
        if (entry is! Map<String, dynamic>) continue;
        final price = entry['price'];
        final since = _day(entry['since']);
        if (price is! num || !price.isFinite || since == null) continue;
        final milli = (price * 1000).round();
        // More than any fuel costs in any currency the app knows.
        if (milli <= 0 || milli > 100000 * 1000) continue;
        fuels[fuel] = FuelPrice(
          priceMilli: milli,
          currency: currency,
          since: since,
        );
      }
      if (fuels.isNotEmpty) result[country] = fuels;
    });
    return result;
  }

  static final _dayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static DateTime? _day(Object? text) {
    if (text is! String || !_dayPattern.hasMatch(text)) return null;
    final day = DateTime.tryParse('${text}T00:00:00Z');
    // Dart turns 31 February into 3 March; that is a typing mistake here.
    if (day == null || day.toIso8601String().substring(0, 10) != text) {
      return null;
    }
    return day;
  }

  static Map<String, dynamic> _object(String? text) {
    if (text == null || text.isEmpty) return const {};
    try {
      final json = jsonDecode(text);
      return json is Map<String, dynamic> ? json : const {};
    } on FormatException {
      return const {};
    }
  }
}
