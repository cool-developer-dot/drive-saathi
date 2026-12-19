import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/enums.dart';

// Public because Drift's generated code (a part of app_database.dart) calls
// these column defaults directly.
const rowIdGenerator = Uuid();

DateTime nowUtc() => DateTime.now().toUtc();

/// Columns every synced table carries, so cloud sync can be added later
/// without a data migration: UUID keys, change time and soft delete.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(() => rowIdGenerator.v4())();
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

// Units: distances in metres, fuel in milli-units (mL, g or Wh), money in
// minor currency units, unit prices in thousandths of the major unit.

@DataClassName('Vehicle')
class Vehicles extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get type => textEnum<VehicleType>()();
  TextColumn get plate => text().nullable()();
  TextColumn get primaryFuel => textEnum<FuelType>()();

  /// The highest reading among the vehicle's live logs since its last meter
  /// reset. The repositories work it out again after every change, so never
  /// write it directly.
  IntColumn get odometerM => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FuelLog')
@TableIndex(name: 'fuel_logs_vehicle_filled', columns: {#vehicleId, #filledAt})
class FuelLogs extends Table with SyncColumns {
  TextColumn get vehicleId => text().references(Vehicles, #id)();
  DateTimeColumn get filledAt => dateTime()();
  IntColumn get odometerM => integer()();
  TextColumn get fuelType => textEnum<FuelType>()();
  IntColumn get quantityMilli => integer()();
  IntColumn get unitPriceMilli => integer()();
  IntColumn get totalMinor => integer()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  BoolColumn get isFullTank => boolean().withDefault(const Constant(true))();
  BoolColumn get missedPrevious =>
      boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Expense')
@TableIndex(
  name: 'expenses_vehicle_occurred',
  columns: {#vehicleId, #occurredAt},
)
class Expenses extends Table with SyncColumns {
  TextColumn get vehicleId => text().references(Vehicles, #id)();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get category => textEnum<ExpenseCategory>()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  IntColumn get odometerM => integer().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ServiceRecord')
class ServiceRecords extends Table with SyncColumns {
  TextColumn get vehicleId => text().references(Vehicles, #id)();
  DateTimeColumn get performedAt => dateTime()();
  TextColumn get kind => textEnum<ServiceKind>()();
  IntColumn get odometerM => integer().nullable()();
  IntColumn get costMinor => integer().nullable()();
  TextColumn get currency => text().withLength(min: 3, max: 3).nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Odometer readings typed in by the user. One is also saved when a vehicle
/// is added, so its starting reading can be corrected like any other log.
@DataClassName('OdometerReading')
@TableIndex(
  name: 'odometer_readings_vehicle_read',
  columns: {#vehicleId, #readAt},
)
class OdometerReadings extends Table with SyncColumns {
  TextColumn get vehicleId => text().references(Vehicles, #id)();
  DateTimeColumn get readAt => dateTime()();
  IntColumn get odometerM => integer()();
  TextColumn get note => text().nullable()();

  /// The first reading on a new or replaced meter. Readings dated before it
  /// no longer count towards the odometer, and mileage never spans it.
  BoolColumn get meterReset => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Something due by a date, a distance, or both.
@DataClassName('Reminder')
class Reminders extends Table with SyncColumns {
  TextColumn get vehicleId => text().references(Vehicles, #id)();
  TextColumn get kind => textEnum<ReminderKind>()();
  TextColumn get customTitle => text().nullable()();

  /// A calendar day, saved as midnight UTC: only its year, month and day
  /// count, so it is the same day in every time zone.
  DateTimeColumn get dueAt => dateTime().nullable()();
  IntColumn get dueOdometerM => integer().nullable()();
  IntColumn get repeatDays => integer().nullable()();
  IntColumn get repeatDistanceM => integer().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  /// When it was last marked as done, and the odometer then. The next due
  /// date and km count from here.
  DateTimeColumn get lastDoneAt => dateTime().nullable()();
  IntColumn get lastDoneOdometerM => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key-value store for app preferences. Not synced.
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();

  @override
  Set<Column> get primaryKey => {settingKey};
}
