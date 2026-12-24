import 'package:drive_saathi/data/remote/remote_store.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:flutter_test/flutter_test.dart';

class _Source implements RemoteSource {
  int fetches = 0;
  String price = '272.89';
  bool online = true;

  @override
  Future<Map<String, String>> fetch() async {
    fetches++;
    if (!online) throw StateError('no internet');
    return {
      'fuel_prices':
          '{"PK": {"currency": "PKR", '
          '"petrol": {"price": $price, "since": "2026-12-16"}}}',
    };
  }
}

void main() {
  late _Source source;
  late MemorySettingsStore settings;
  late DateTime now;
  late RemoteStore store;

  setUp(() {
    source = _Source();
    settings = MemorySettingsStore();
    now = DateTime(2026, 12, 21, 10);
    store = RemoteStore(source: source, settings: settings, clock: () => now);
  });

  Future<int?> storedPrice() async =>
      (await store.stored()).priceOf('PK', FuelType.petrol)?.priceMilli;

  test('what was fetched is there after a restart, without internet', () async {
    expect(await storedPrice(), isNull);
    expect(
      (await store.refresh())!.priceOf('PK', FuelType.petrol)!.priceMilli,
      272890,
    );
    source.online = false;
    expect(await storedPrice(), 272890);
  });

  test('asks again after twelve hours, not before', () async {
    await store.refresh();
    source.price = '280';
    now = now.add(const Duration(hours: 11));
    expect(await store.refresh(), isNull);
    expect(source.fetches, 1);

    now = now.add(const Duration(hours: 2));
    await store.refresh();
    expect(source.fetches, 2);
    expect(await storedPrice(), 280000);
  });

  test('no internet keeps the old values, but not for ever', () async {
    await store.refresh();
    source.online = false;
    now = now.add(const Duration(days: 29));
    expect(await store.refresh(), isNull);
    expect(await storedPrice(), 272890);

    now = now.add(const Duration(days: 2));
    expect(await storedPrice(), isNull);
  });

  test('a phone whose clock was set back asks again', () async {
    await store.refresh();
    now = DateTime(2026, 1, 1);
    await store.refresh();
    expect(source.fetches, 2);
  });

  test('damaged stored values are the same as none', () async {
    await store.refresh();
    await settings.writeAll({'remote.values': '{"fuel_prices": 5}'});
    expect(await storedPrice(), isNull);
  });
}
