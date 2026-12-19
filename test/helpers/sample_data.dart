import 'package:drift/drift.dart' show Value;
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/expense_repository.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/odometer_repository.dart';
import 'package:drive_saathi/data/repositories/service_repository.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';

const cityId = 'vehicle-1';
const bikeId = 'vehicle-2';
const _km = 1000;

/// Adds a vehicle with a fixed id and its starting reading.
Future<void> addVehicle(
  AppDatabase db, {
  required String id,
  required String name,
  required VehicleType type,
  required FuelType fuel,
  String? plate,
  required int odometerKm,
  required DateTime createdAt,
  int sortOrder = 0,
}) async {
  await db
      .into(db.vehicles)
      .insert(
        VehiclesCompanion.insert(
          id: Value(id),
          createdAt: Value(createdAt),
          updatedAt: Value(createdAt),
          name: name,
          type: type,
          plate: Value(plate),
          primaryFuel: fuel,
          odometerM: Value(odometerKm * _km),
          sortOrder: Value(sortOrder),
        ),
      );
  await db
      .into(db.odometerReadings)
      .insert(
        OdometerReadingsCompanion.insert(
          vehicleId: id,
          readAt: createdAt,
          odometerM: odometerKm * _km,
        ),
      );
}

/// Two vehicles and a few weeks of every kind of log. Every time is near
/// midday UTC so the local date is the same in Pakistan and in CI (UTC).
Future<void> seedSampleLogs(AppDatabase db, {String currency = 'PKR'}) async {
  final vehicles = VehicleRepository(db);
  await addVehicle(
    db,
    id: cityId,
    name: 'Honda City',
    type: VehicleType.car,
    fuel: FuelType.petrol,
    plate: 'LEA-1234',
    odometerKm: 41200,
    createdAt: DateTime.utc(2026, 11, 1, 12),
  );
  await addVehicle(
    db,
    id: bikeId,
    name: 'Honda CD 70',
    type: VehicleType.bike,
    fuel: FuelType.petrol,
    plate: 'LEB-786',
    odometerKm: 18300,
    createdAt: DateTime.utc(2026, 11, 2, 12),
    sortOrder: 1,
  );

  final fuel = FuelLogRepository(db, vehicles);
  Future<void> fill(
    String vehicle,
    DateTime at,
    int km,
    int litresTimes100,
    int totalMajor, {
    bool full = true,
  }) => fuel.add(
    FuelLogInput(
      vehicleId: vehicle,
      filledAt: at,
      odometerM: km * _km,
      fuelType: FuelType.petrol,
      quantityMilli: litresTimes100 * 10,
      unitPriceMilli: 272890,
      totalMinor: totalMajor * 100,
      currency: currency,
      isFullTank: full,
    ),
  );

  await fill(cityId, DateTime.utc(2026, 11, 20, 10), 41500, 3500, 9551);
  await fill(
    cityId,
    DateTime.utc(2026, 12, 2, 11),
    41700,
    1000,
    2729,
    full: false,
  );
  await fill(cityId, DateTime.utc(2026, 12, 9, 11), 42000, 3000, 8187);
  await fill(cityId, DateTime.utc(2026, 12, 18, 12), 42500, 4000, 10916);
  await fill(bikeId, DateTime.utc(2026, 12, 15, 10), 18500, 400, 1092);

  await ExpenseRepository(db, vehicles).add(
    ExpenseInput(
      vehicleId: cityId,
      occurredAt: DateTime.utc(2026, 12, 12, 11),
      category: ExpenseCategory.tokenTax,
      amountMinor: 1050000,
      currency: currency,
      note: 'Excise office',
    ),
  );
  await ServiceRepository(db, vehicles).add(
    ServiceInput(
      vehicleId: cityId,
      performedAt: DateTime.utc(2026, 12, 5, 12),
      kind: ServiceKind.oilChange,
      odometerM: 41800 * _km,
      costMinor: 650000,
      currency: currency,
    ),
  );
  await OdometerRepository(db, vehicles).add(
    OdometerInput(
      vehicleId: cityId,
      readAt: DateTime.utc(2026, 12, 20, 12),
      odometerM: 42600 * _km,
    ),
  );
}

/// Reminders for the two sample vehicles, in every state the list shows.
/// The city car is at 42,600 km and "today" is 21 Dec 2026.
Future<void> seedReminders(AppDatabase db) async {
  var order = 0;
  Future<void> add(
    String vehicle,
    ReminderKind kind, {
    String? title,
    DateTime? dueAt,
    int? dueKm,
    int? repeatDays,
    int? repeatKm,
    int? lastDoneKm,
    bool enabled = true,
  }) => db
      .into(db.reminders)
      .insert(
        RemindersCompanion.insert(
          vehicleId: vehicle,
          kind: kind,
          customTitle: Value(title),
          dueAt: Value(dueAt),
          dueOdometerM: Value(dueKm == null ? null : dueKm * _km),
          repeatDays: Value(repeatDays),
          repeatDistanceM: Value(repeatKm == null ? null : repeatKm * _km),
          lastDoneOdometerM: Value(
            lastDoneKm == null ? null : lastDoneKm * _km,
          ),
          isEnabled: Value(enabled),
          createdAt: Value(DateTime.utc(2026, 11, 1, 12, order++)),
        ),
      );

  await add(
    cityId,
    ReminderKind.oilChange,
    dueKm: 42800,
    repeatKm: 5000,
    lastDoneKm: 37800,
  );
  await add(
    cityId,
    ReminderKind.insurance,
    dueAt: DateTime.utc(2026, 12, 15),
    repeatDays: 365,
  );
  await add(cityId, ReminderKind.tokenTax, repeatDays: 365);
  await add(
    cityId,
    ReminderKind.service,
    dueAt: DateTime.utc(2027, 2, 20),
    dueKm: 50000,
    repeatDays: 365,
    repeatKm: 10000,
  );
  await add(
    cityId,
    ReminderKind.custom,
    title: 'Wash and wax',
    dueAt: DateTime.utc(2026, 12, 30),
  );
  await add(bikeId, ReminderKind.oilChange, dueKm: 19300, repeatKm: 1000);
}
