import 'package:drift/native.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/history_repository.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/data/statistics/usage_statistics.dart';
import 'package:drive_saathi/domain/country/country_profile.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_statistics.dart';

void main() {
  late FakeStatistics platform;
  late MemorySettingsStore settings;
  late UsageStatistics statistics;
  late DateTime now;
  final pk = CountryProfile.byCode('PK');
  final de = CountryProfile.byCode('DE');

  void begin([Map<String, String>? stored]) {
    platform = FakeStatistics();
    settings = MemorySettingsStore(stored);
    now = DateTime.now();
    statistics = UsageStatistics(
      platform: platform,
      settings: settings,
      clock: () => now,
    );
  }

  setUp(begin);

  test(
    'on in Pakistan; off in Europe and until the country is known',
    () async {
      const askFirst = {'GB', 'DE', 'FR', 'IT', 'ES', 'NL', 'IE'};
      for (final country in CountryProfile.all) {
        expect(
          await statistics.isOn(country),
          !askFirst.contains(country.code),
          reason: country.code,
        );
      }
      expect(await statistics.isOn(null), isFalse);
    },
  );

  test('where it is off, nothing is even started', () async {
    await statistics.start(de);
    await statistics.count(UsageEvent.reminderCreated);
    expect(platform.calls, isEmpty);
  });

  test("the driver's own choice wins, in every country", () async {
    await statistics.start(de);
    await statistics.setOn(true);
    await statistics.count(UsageEvent.backupDone);
    expect(platform.calls, ['on', 'backup_done']);

    begin({UsageStatistics.settingKey: 'false'});
    await statistics.start(pk);
    await statistics.count(UsageEvent.backupDone);
    expect(platform.calls, isEmpty);
  });

  test('moving to Europe stops it', () async {
    await statistics.start(pk);
    await statistics.start(de);
    await statistics.count(UsageEvent.backupDone);
    expect(platform.calls, ['on', 'off']);
  });

  test('the switch stops it at once', () async {
    await statistics.start(pk);
    await statistics.setOn(false);
    await statistics.count(UsageEvent.backupDone);
    expect(platform.calls, ['on', 'off']);
  });

  test('a failure never reaches the app', () async {
    platform.fails = true;
    await statistics.start(pk);
    await statistics.count(UsageEvent.backupDone);
    await statistics.setOn(false);
  });

  group('logs', () {
    late AppDatabase db;
    late FuelLogRepository fuel;
    late String vehicle;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final vehicles = VehicleRepository(db);
      fuel = FuelLogRepository(db, vehicles);
      vehicle = await vehicles.add(
        const VehicleInput(
          name: 'City',
          type: VehicleType.car,
          primaryFuel: FuelType.petrol,
        ),
        odometerM: 0,
      );
      await statistics.start(pk);
      platform.calls.clear();
    });

    Future<void> fill({bool full = true}) async {
      await fuel.add(
        FuelLogInput(
          vehicleId: vehicle,
          filledAt: DateTime.now().toUtc(),
          odometerM: 42000000,
          fuelType: FuelType.petrol,
          quantityMilli: 30000,
          unitPriceMilli: 272890,
          totalMinor: 818670,
          currency: 'PKR',
          isFullTank: full,
        ),
      );
    }

    Future<List<String>> look() async {
      platform.calls.clear();
      await statistics.logsChanged(await HistoryRepository(db).load());
      return [...platform.calls];
    }

    test('the first log, the second full tank, and each week once', () async {
      expect(await look(), isEmpty);
      await fill();
      expect(await look(), ['first_log', 'week_with_log']);
      expect(await look(), isEmpty);
      await fill(full: false);
      expect(await look(), isEmpty);
      await fill();
      expect(await look(), ['second_full_fill_up']);

      // The next week, with a log again.
      now = now.add(const Duration(days: 7));
      await db.customStatement('UPDATE fuel_logs SET created_at = ?', [
        now.toUtc().toIso8601String(),
      ]);
      expect(await look(), ['week_with_log']);
    });

    test('records that came back from a backup are not counted', () async {
      await fill();
      now = now.add(const Duration(hours: 1));
      expect(await look(), isEmpty);
    });
  });
}
