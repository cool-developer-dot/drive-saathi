import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/expense_repository.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/odometer_repository.dart';
import 'package:drive_saathi/data/repositories/service_repository.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:flutter_test/flutter_test.dart';

const _km = 1000;

void main() {
  late AppDatabase db;
  late VehicleRepository vehicles;
  late FuelLogRepository fuel;
  late ExpenseRepository expenses;
  late ServiceRepository services;
  late OdometerRepository odometer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    vehicles = VehicleRepository(db);
    fuel = FuelLogRepository(db, vehicles);
    expenses = ExpenseRepository(db, vehicles);
    services = ServiceRepository(db, vehicles);
    odometer = OdometerRepository(db, vehicles);
  });

  tearDown(() => db.close());

  Future<String> addCity({int odometerKm = 42000}) => vehicles.add(
    const VehicleInput(
      name: 'Honda City',
      type: VehicleType.car,
      primaryFuel: FuelType.petrol,
      plate: 'LEA-1234',
    ),
    odometerM: odometerKm * _km,
  );

  Future<int> odometerOf(String vehicleId) async =>
      (await vehicles.findById(vehicleId))!.odometerM;

  FuelLogInput fill(
    String vehicleId,
    int odometerKm, {
    FuelType type = FuelType.petrol,
    int quantityMilli = 30000,
    int unitPriceMilli = 272890,
    bool fullTank = true,
    DateTime? at,
  }) => FuelLogInput(
    vehicleId: vehicleId,
    filledAt: at ?? DateTime.utc(2026, 12, 21),
    odometerM: odometerKm * _km,
    fuelType: type,
    quantityMilli: quantityMilli,
    unitPriceMilli: unitPriceMilli,
    totalMinor: 818670,
    currency: 'PKR',
    isFullTank: fullTank,
  );

  group('vehicles', () {
    test('adding one saves its starting odometer reading', () async {
      final id = await addCity();
      expect(await odometerOf(id), 42000 * _km);
      final readings = await odometer.watchForVehicle(id).first;
      expect(readings.single.odometerM, 42000 * _km);
    });

    test('editing changes name, type, plate and fuel', () async {
      final id = await addCity();
      final saved = await vehicles.update(
        id,
        const VehicleInput(
          name: '  City Aspire ',
          type: VehicleType.car,
          primaryFuel: FuelType.cng,
          plate: '   ',
        ),
      );
      expect(saved, isTrue);
      final vehicle = (await vehicles.findById(id))!;
      expect(vehicle.name, 'City Aspire');
      expect(vehicle.primaryFuel, FuelType.cng);
      expect(vehicle.plate, isNull);
      expect(vehicle.odometerM, 42000 * _km);
    });

    test('deleting hides its logs, and Undo brings all back', () async {
      final id = await addCity();
      final other = await addCity(odometerKm: 1000);
      await fuel.add(fill(id, 42500));
      final expenseId = await expenses.add(
        ExpenseInput(
          vehicleId: id,
          occurredAt: DateTime.utc(2026, 12, 22),
          category: ExpenseCategory.parking,
          amountMinor: 10000,
          currency: 'PKR',
        ),
      );
      await services.add(
        ServiceInput(
          vehicleId: id,
          performedAt: DateTime.utc(2026, 12, 23),
          kind: ServiceKind.oilChange,
        ),
      );
      await fuel.add(fill(other, 1200));

      final deletion = await vehicles.delete(id);
      expect(await vehicles.findById(id), isNull);
      expect(await fuel.watchForVehicle(id).first, isEmpty);
      expect(await expenses.findById(expenseId), isNull);
      expect(await services.watchForVehicle(id).first, isEmpty);
      expect(await odometer.watchForVehicle(id).first, isEmpty);
      expect(await fuel.watchForVehicle(other).first, hasLength(1));
      expect((await vehicles.watchActive().first).map((v) => v.id), [other]);

      await vehicles.restore(deletion);
      expect(await odometerOf(id), 42500 * _km);
      expect(await fuel.watchForVehicle(id).first, hasLength(1));
      expect(await expenses.findById(expenseId), isNotNull);
      expect(await services.watchForVehicle(id).first, hasLength(1));
      expect(await odometer.watchForVehicle(id).first, hasLength(1));
    });

    test('Undo of a vehicle leaves logs deleted before it deleted', () async {
      final id = await addCity();
      final kept = await fuel.add(fill(id, 42300));
      final dropped = await fuel.add(fill(id, 42600));
      await fuel.delete(dropped);

      await vehicles.restore(await vehicles.delete(id));

      expect(await fuel.findById(kept), isNotNull);
      expect(await fuel.findById(dropped), isNull);
      expect(await odometerOf(id), 42300 * _km);
    });

    test('Undo tells apart deletes within the same millisecond', () async {
      final id = await addCity();
      final dropped = await fuel.add(fill(id, 42600));
      final deletion = await vehicles.delete(id);
      final justBefore = deletion.at.subtract(const Duration(microseconds: 1));
      await (db.update(db.fuelLogs)..where((f) => f.id.equals(dropped))).write(
        FuelLogsCompanion(deletedAt: Value(justBefore)),
      );

      await vehicles.restore(deletion);

      expect(await vehicles.findById(id), isNotNull);
      expect(await fuel.findById(dropped), isNull);
    });

    test('deleting a vehicle hides its reminders too', () async {
      final id = await addCity();
      await db
          .into(db.reminders)
          .insert(
            RemindersCompanion.insert(
              vehicleId: id,
              kind: ReminderKind.insurance,
            ),
          );
      final deletion = await vehicles.delete(id);
      final live = db.select(db.reminders)..where((r) => r.deletedAt.isNull());
      expect(await live.get(), isEmpty);
      await vehicles.restore(deletion);
      expect(await live.get(), hasLength(1));
    });
  });

  group('fuel logs', () {
    test('saves petrol, CNG and electric in their own units', () async {
      final id = await addCity();
      await fuel.add(fill(id, 42100, quantityMilli: 30500));
      await fuel.add(fill(id, 42200, type: FuelType.cng, quantityMilli: 8250));
      await fuel.add(
        fill(id, 42300, type: FuelType.electric, quantityMilli: 40000),
      );
      final logs = await fuel.watchForVehicle(id).first;
      expect(
        {for (final log in logs) log.fuelType: log.quantityMilli},
        {FuelType.petrol: 30500, FuelType.cng: 8250, FuelType.electric: 40000},
      );
    });

    test('a partial fill-up keeps its full-tank switch off', () async {
      final id = await addCity();
      final logId = await fuel.add(fill(id, 42100, fullTank: false));
      expect((await fuel.findById(logId))!.isFullTank, isFalse);
    });

    test('fixing a typo in the odometer lowers the vehicle again', () async {
      final id = await addCity();
      final logId = await fuel.add(fill(id, 425000));
      expect(await odometerOf(id), 425000 * _km);

      final saved = await fuel.update(logId, fill(id, 42500));
      expect(saved, isTrue);
      expect(await odometerOf(id), 42500 * _km);
      expect((await fuel.findById(logId))!.odometerM, 42500 * _km);
    });

    test('delete and Undo move the odometer back and forth', () async {
      final id = await addCity();
      await fuel.add(fill(id, 42300));
      final latest = await fuel.add(fill(id, 42600));

      final deletion = (await fuel.delete(latest))!;
      expect(await fuel.findById(latest), isNull);
      expect(await odometerOf(id), 42300 * _km);

      await fuel.restore(deletion);
      expect(await fuel.findById(latest), isNotNull);
      expect(await odometerOf(id), 42600 * _km);
    });

    test('an old Undo cannot bring back a row deleted again', () async {
      final id = await addCity();
      final logId = await fuel.add(fill(id, 42300));
      final first = (await fuel.delete(logId))!;
      await fuel.restore(first);
      await fuel.delete(logId);

      await fuel.restore(first);
      expect(await fuel.findById(logId), isNull);
    });

    test('a deleted fill-up cannot be edited', () async {
      final id = await addCity();
      final logId = await fuel.add(fill(id, 42300));
      await fuel.delete(logId);
      expect(await fuel.update(logId, fill(id, 42400)), isFalse);
      expect(await fuel.delete(logId), isNull);
    });

    test('moving a fill-up to another vehicle updates both', () async {
      final city = await addCity();
      final bike = await addCity(odometerKm: 1000);
      final logId = await fuel.add(fill(city, 50000));

      await fuel.update(logId, fill(bike, 1200));
      expect(await odometerOf(city), 42000 * _km);
      expect(await odometerOf(bike), 1200 * _km);
    });

    test('the pre-filled price skips deleted fill-ups', () async {
      final id = await addCity();
      await fuel.add(
        fill(id, 42100, unitPriceMilli: 260000, at: DateTime.utc(2026, 12, 1)),
      );
      final latest = await fuel.add(
        fill(id, 42300, unitPriceMilli: 272890, at: DateTime.utc(2026, 12, 9)),
      );
      Future<int?> last() async =>
          (await fuel.lastPrice(FuelType.petrol, 'PKR'))?.priceMilli;
      expect(await last(), 272890);
      await fuel.delete(latest);
      expect(await last(), 260000);
    });
  });

  group('expenses, services and odometer readings', () {
    test('expense add, edit, delete and Undo', () async {
      final id = await addCity();
      ExpenseInput challan(int amount, {int? odometerKm}) => ExpenseInput(
        vehicleId: id,
        occurredAt: DateTime.utc(2026, 12, 22),
        category: ExpenseCategory.challan,
        amountMinor: amount,
        currency: 'PKR',
        odometerM: odometerKm == null ? null : odometerKm * _km,
        note: 'Signal',
      );

      final expenseId = await expenses.add(challan(50000, odometerKm: 42800));
      expect(await odometerOf(id), 42800 * _km);

      await expenses.update(expenseId, challan(75000));
      final edited = (await expenses.findById(expenseId))!;
      expect(edited.amountMinor, 75000);
      expect(edited.odometerM, isNull);
      expect(await odometerOf(id), 42000 * _km);

      final deletion = (await expenses.delete(expenseId))!;
      expect(await expenses.watchForVehicle(id).first, isEmpty);
      await expenses.restore(deletion);
      expect(await expenses.watchForVehicle(id).first, hasLength(1));
    });

    test('service add, edit, delete and Undo', () async {
      final id = await addCity();
      final serviceId = await services.add(
        ServiceInput(
          vehicleId: id,
          performedAt: DateTime.utc(2026, 12, 20),
          kind: ServiceKind.oilChange,
          odometerM: 42500 * _km,
          costMinor: 650000,
          currency: 'PKR',
        ),
      );
      expect(await odometerOf(id), 42500 * _km);

      await services.update(
        serviceId,
        ServiceInput(
          vehicleId: id,
          performedAt: DateTime.utc(2026, 12, 20),
          kind: ServiceKind.brakes,
          odometerM: 42400 * _km,
        ),
      );
      final edited = (await services.findById(serviceId))!;
      expect(edited.kind, ServiceKind.brakes);
      expect(edited.costMinor, isNull);
      expect(edited.currency, isNull);
      expect(await odometerOf(id), 42400 * _km);

      final deletion = (await services.delete(serviceId))!;
      expect(await odometerOf(id), 42000 * _km);
      await services.restore(deletion);
      expect(await odometerOf(id), 42400 * _km);
    });

    test('odometer readings add, edit, delete and Undo', () async {
      final id = await addCity();
      final readingId = await odometer.add(
        OdometerInput(
          vehicleId: id,
          readAt: DateTime.utc(2026, 12, 24),
          odometerM: 43000 * _km,
        ),
      );
      expect(await odometerOf(id), 43000 * _km);

      await odometer.update(
        readingId,
        OdometerInput(
          vehicleId: id,
          readAt: DateTime.utc(2026, 12, 24),
          odometerM: 42900 * _km,
          note: 'Checked at the pump',
        ),
      );
      expect(await odometerOf(id), 42900 * _km);

      final deletion = (await odometer.delete(readingId))!;
      expect(await odometerOf(id), 42000 * _km);
      await odometer.restore(deletion);
      expect(await odometerOf(id), 42900 * _km);
    });

    test('the starting reading can be corrected like any log', () async {
      final id = await addCity(odometerKm: 420000);
      final start = (await odometer.watchForVehicle(id).first).single;
      await odometer.update(
        start.id,
        OdometerInput(
          vehicleId: id,
          readAt: start.readAt,
          odometerM: 42000 * _km,
        ),
      );
      expect(await odometerOf(id), 42000 * _km);
    });

    test('a confirmed meter reset starts the odometer again', () async {
      final id = await addCity(odometerKm: 98000);
      // The start of the odometer is saved with today's real date.
      final tomorrow = DateTime.now().toUtc().add(const Duration(days: 1));
      await fuel.add(fill(id, 150, at: tomorrow), meterReset: true);
      expect(await odometerOf(id), 150 * _km);

      final resets = (await odometer.watchForVehicle(id).first).where(
        (r) => r.meterReset,
      );
      expect(resets.single.odometerM, 150 * _km);

      final timeline = await vehicles.timeline(id);
      expect(timeline.highestUpTo(DateTime.now().toUtc()), 98000 * _km);

      // Deleting the reset brings the old meter back.
      await odometer.delete(resets.single.id);
      expect(await odometerOf(id), 98000 * _km);
    });

    test('expenses and services can mark a reset too', () async {
      final id = await addCity(odometerKm: 98000);
      await expenses.add(
        ExpenseInput(
          vehicleId: id,
          occurredAt: DateTime.utc(2026, 12, 25),
          category: ExpenseCategory.repair,
          amountMinor: 900000,
          currency: 'PKR',
          odometerM: 20 * _km,
        ),
        meterReset: true,
      );
      expect(await odometerOf(id), 20 * _km);
      await services.add(
        ServiceInput(
          vehicleId: id,
          performedAt: DateTime.utc(2026, 12, 26),
          kind: ServiceKind.generalService,
        ),
        meterReset: true,
      );
      expect(await odometerOf(id), 20 * _km);
    });

    test('an odometer reading can itself be the reset', () async {
      final id = await addCity(odometerKm: 98000);
      await odometer.add(
        OdometerInput(
          vehicleId: id,
          readAt: DateTime.utc(2026, 12, 25),
          odometerM: 5 * _km,
          meterReset: true,
        ),
      );
      expect(await odometerOf(id), 5 * _km);
    });

    test('with no readings left, the odometer stays as it was', () async {
      final id = await addCity();
      final start = (await odometer.watchForVehicle(id).first).single;
      await odometer.delete(start.id);
      expect(await odometerOf(id), 42000 * _km);
    });
  });
}
