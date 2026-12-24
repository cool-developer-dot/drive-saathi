import 'package:drift/drift.dart';

import '../../domain/mileage.dart';
import '../db/app_database.dart';

/// One row in History: any kind of log.
sealed class LogEntry {
  const LogEntry();

  String get id;
  String get vehicleId;
  DateTime get at;

  /// When it was typed in, whatever day it is about.
  DateTime get savedAt;
}

class FuelEntryRow extends LogEntry {
  const FuelEntryRow(this.log, {this.mileage});

  final FuelLog log;

  /// Mileage for the interval this full tank closes, if it closes one.
  final MileageInterval? mileage;

  @override
  String get id => log.id;
  @override
  String get vehicleId => log.vehicleId;
  @override
  DateTime get at => log.filledAt;
  @override
  DateTime get savedAt => log.createdAt;
}

class ExpenseEntryRow extends LogEntry {
  const ExpenseEntryRow(this.expense);

  final Expense expense;

  @override
  String get id => expense.id;
  @override
  String get vehicleId => expense.vehicleId;
  @override
  DateTime get at => expense.occurredAt;
  @override
  DateTime get savedAt => expense.createdAt;
}

class ServiceEntryRow extends LogEntry {
  const ServiceEntryRow(this.service);

  final ServiceRecord service;

  @override
  String get id => service.id;
  @override
  String get vehicleId => service.vehicleId;
  @override
  DateTime get at => service.performedAt;
  @override
  DateTime get savedAt => service.createdAt;
}

class OdometerEntryRow extends LogEntry {
  const OdometerEntryRow(this.reading);

  final OdometerReading reading;

  @override
  String get id => reading.id;
  @override
  String get vehicleId => reading.vehicleId;
  @override
  DateTime get at => reading.readAt;
  @override
  DateTime get savedAt => reading.createdAt;
}

/// Every live log of every live vehicle, newest first.
class HistoryData {
  const HistoryData({required this.vehicles, required this.entries});

  final List<Vehicle> vehicles;
  final List<LogEntry> entries;

  static const empty = HistoryData(vehicles: [], entries: []);
}

class HistoryRepository {
  HistoryRepository(this._db);

  final AppDatabase _db;

  /// Emits now and again after every change to a vehicle or log.
  Stream<HistoryData> watchAll() async* {
    yield await load();
    final changes = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.vehicles,
        _db.fuelLogs,
        _db.expenses,
        _db.serviceRecords,
        _db.odometerReadings,
      ]),
    );
    await for (final _ in changes) {
      yield await load();
    }
  }

  Future<HistoryData> load() async {
    final vehicles =
        await (_db.select(_db.vehicles)
              ..where((v) => v.deletedAt.isNull())
              ..orderBy([
                (v) => OrderingTerm.asc(v.sortOrder),
                (v) => OrderingTerm.asc(v.createdAt),
              ]))
            .get();
    final fuel = await (_db.select(
      _db.fuelLogs,
    )..where((t) => t.deletedAt.isNull())).get();
    final expenses = await (_db.select(
      _db.expenses,
    )..where((t) => t.deletedAt.isNull())).get();
    final services = await (_db.select(
      _db.serviceRecords,
    )..where((t) => t.deletedAt.isNull())).get();
    final readings = await (_db.select(
      _db.odometerReadings,
    )..where((t) => t.deletedAt.isNull())).get();

    final live = {for (final v in vehicles) v.id};
    // The reading saved with a new vehicle belongs to the vehicle (its form
    // corrects it), not to the driver's log.
    final created = {for (final v in vehicles) v.id: v.createdAt};
    bool isStarting(OdometerReading r) =>
        !r.meterReset && r.readAt == created[r.vehicleId];
    final mileage = <String, MileageInterval>{};
    for (final vehicleId in live) {
      final intervals = Mileage.intervals(
        [
          for (final log in fuel)
            if (log.vehicleId == vehicleId) fillUpOf(log),
        ],
        meterResets: [
          for (final r in readings)
            if (r.vehicleId == vehicleId && r.meterReset) r.readAt,
        ],
      );
      for (final interval in intervals) {
        mileage[interval.endFillUpId] = interval;
      }
    }

    final entries =
        <LogEntry>[
            for (final log in fuel) FuelEntryRow(log, mileage: mileage[log.id]),
            for (final e in expenses) ExpenseEntryRow(e),
            for (final s in services) ServiceEntryRow(s),
            for (final r in readings)
              if (!isStarting(r)) OdometerEntryRow(r),
          ].where((e) => live.contains(e.vehicleId)).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return HistoryData(vehicles: vehicles, entries: entries);
  }
}

FillUp fillUpOf(FuelLog log) => FillUp(
  id: log.id,
  at: log.filledAt,
  odometerM: log.odometerM,
  fuelType: log.fuelType,
  quantityMilli: log.quantityMilli,
  isFullTank: log.isFullTank,
  missedPrevious: log.missedPrevious,
);
