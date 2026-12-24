import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/remote_values.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RemoteValues prices(String json) => RemoteValues.parse({'fuel_prices': json});
  RemoteValues ads(String json) => RemoteValues.parse({'ads': json});

  test('reads a price with its currency and the day it changed', () {
    final values = prices(
      '{"PK": {"currency": "PKR", '
      '"petrol": {"price": 272.89, "since": "2026-12-16"}}}',
    );
    expect(
      values.priceOf('PK', FuelType.petrol),
      FuelPrice(
        priceMilli: 272890,
        currency: 'PKR',
        since: DateTime.utc(2026, 12, 16),
      ),
    );
    expect(values.priceOf('PK', FuelType.diesel), isNull);
    expect(values.priceOf('AE', FuelType.petrol), isNull);
    expect(values.priceOf(null, FuelType.petrol), isNull);
  });

  test('one wrong price does not take the right ones with it', () {
    final values = prices('''
{
  "PK": {"currency": "PKR",
    "petrol": {"price": "272.89", "since": "2026-12-16"},
    "diesel": {"price": 279.65, "since": "2026-12-16"},
    "cng": {"price": -5, "since": "2026-12-16"},
    "lpg": {"price": 250, "since": "2026-02-31"},
    "electric": {"price": 50}},
  "AE": {"petrol": {"price": 2.62, "since": "2026-12-01"}},
  "GB": 7,
  "IN": {"currency": "INR", "petrol": {"price": 1e12, "since": "2026-12-01"}}
}''');
    expect(values.prices.keys, ['PK']);
    expect(values.prices['PK']!.keys, [FuelType.diesel]);
  });

  test('anything that is not what we expect means no values', () {
    for (final text in ['', 'price', '[]', '{', 'null', '{"PK":']) {
      expect(prices(text).prices, isEmpty, reason: text);
      expect(ads(text).placesOff, isEmpty, reason: text);
      expect(ads(text).freeVehicles, 3, reason: text);
    }
  });

  test('ads can be switched off for each place', () {
    expect(ads('{"history": false, "dashboard": true}').placesOff, {
      AdPlace.history,
    });
  });

  test('the free vehicles can go up, never below three', () {
    expect(ads('{"free_vehicles": 5}').freeVehicles, 5);
    for (final fewer in ['0', '2', '-1', '"9"', '4.5']) {
      expect(ads('{"free_vehicles": $fewer}').freeVehicles, 3, reason: fewer);
    }
  });
}
