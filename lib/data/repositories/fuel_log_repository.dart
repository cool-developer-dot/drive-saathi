import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'soft_delete.dart';
import 'vehicle_repository.dart';

/// A fill-up as typed in Add fuel, used both to add and to edit.
class FuelLogInput {
  const FuelLogInput({
    required this.vehicleId,
    required this.filledAt,
    required this.odometerM,
    required this.fuelType,
    required this.quantityMilli,
    required this.unitPriceMilli,
    required this.totalMinor,
    required this.currency,
    required this.isFullTank,
    this.missedPrevious = false,
    this.note,
  });

  final String vehicleId;
  final DateTime filledAt;
  final int odometerM;
  final FuelType fuelType;
  final int quantityMilli;
  final int unitPriceMilli;
  final int totalMinor;
  final String currency;
  final bool isFullTank;

  /// The driver skipped logging the fill-up before this one, so mileage
  /// must not be worked out across the gap.
  final bool missedPrevious;
  final String? note;

  FuelLogsCompanion toCompanion() => FuelLogsCompanion(
    vehicleId: Value(vehicleId),
    filledAt: Value(filledAt.toUtc()),
    odometerM: Value(odometerM),
    fuelType: Value(fuelType),
    quantityMilli: Value(quantityMilli),
    unitPriceMilli: Value(unitPriceMilli),
    totalMinor: Value(totalMinor),
    currency: Value(currency),
    isFullTank: Value(isFullTank),
    missedPrevious: Value(missedPrevious),
    note: Value(note),
  );
}

class FuelLogRepository {
  FuelLogRepository(this._db, this._vehicles);

  final AppDatabase _db;
  final VehicleRepository _vehicles;

  /// Saves a fill-up and moves the vehicle's odometer forward.
  /// Saves a new entry. With [meterReset], the driver confirmed that a
  /// lower odometer means the meter was replaced.
  Future<String> add(FuelLogInput log, {bool meterReset = false}) {
    return _db.transaction(() async {
      final row = await _db
          .into(_db.fuelLogs)
          .insertReturning(log.toCompanion());
      if (meterReset) {
        await _vehicles.markMeterReset(
          log.vehicleId,
          at: log.filledAt,
          odometerM: log.odometerM,
        );
      }
      await _vehicles.refreshOdometer(log.vehicleId);
      return row.id;
    });
  }

  /// Replaces every field of a fill-up. Returns false when it is gone.
  Future<bool> update(String id, FuelLogInput log, {bool meterReset = false}) {
    return _db.transaction(() async {
      final before = await findById(id);
      if (before == null) return false;
      await (_db.update(_db.fuelLogs)..where((f) => f.id.equals(id))).write(
        log.toCompanion().copyWith(updatedAt: Value(nowUtc())),
      );
      if (meterReset) {
        await _vehicles.markMeterReset(
          log.vehicleId,
          at: log.filledAt,
          odometerM: log.odometerM,
        );
      }
      await _vehicles.refreshOdometer(log.vehicleId);
      if (before.vehicleId != log.vehicleId) {
        await _vehicles.refreshOdometer(before.vehicleId);
      }
      return true;
    });
  }

  Future<Deletion?> delete(String id) {
    return _db.transaction(() async {
      final log = await findById(id);
      if (log == null) return null;
      final at = nowUtc();
      await _db.hideRows(_db.fuelLogs, (f) => f.id.equals(id), at);
      await _vehicles.refreshOdometer(log.vehicleId);
      return Deletion(id: id, at: at);
    });
  }

  /// Undo for [delete].
  Future<void> restore(Deletion deletion) {
    return _db.transaction(() async {
      await _db.restoreRows(
        _db.fuelLogs,
        (f) => f.id.equals(deletion.id),
        deletion.at,
      );
      final log = await findById(deletion.id);
      if (log != null) await _vehicles.refreshOdometer(log.vehicleId);
    });
  }

  Future<FuelLog?> findById(String id) {
    final query = _db.select(_db.fuelLogs)
      ..where((f) => f.id.equals(id) & f.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  /// The most recent price paid for [fuelType] in [currency].
  Future<({int priceMilli, DateTime at})?> lastPrice(
    FuelType fuelType,
    String currency,
  ) async {
    final query = _db.select(_db.fuelLogs)
      ..where(
        (f) =>
            f.fuelType.equalsValue(fuelType) &
            f.currency.equals(currency) &
            f.deletedAt.isNull(),
      )
      ..orderBy([(f) => OrderingTerm.desc(f.filledAt)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null
        ? null
        : (priceMilli: row.unitPriceMilli, at: row.filledAt);
  }

  /// Newest first.
  Stream<List<FuelLog>> watchForVehicle(String vehicleId) {
    final query = _db.select(_db.fuelLogs)
      ..where((f) => f.vehicleId.equals(vehicleId) & f.deletedAt.isNull())
      ..orderBy([
        (f) => OrderingTerm.desc(f.filledAt),
        (f) => OrderingTerm.desc(f.odometerM),
      ]);
    return query.watch();
  }
}
