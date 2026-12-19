import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/tables.dart';
import 'soft_delete.dart';
import 'vehicle_repository.dart';

/// An odometer reading as typed in the odometer form.
class OdometerInput {
  const OdometerInput({
    required this.vehicleId,
    required this.readAt,
    required this.odometerM,
    this.note,
    this.meterReset = false,
  });

  final String vehicleId;
  final DateTime readAt;
  final int odometerM;
  final String? note;

  /// The first reading on a new or replaced meter.
  final bool meterReset;

  OdometerReadingsCompanion toCompanion() => OdometerReadingsCompanion(
    vehicleId: Value(vehicleId),
    readAt: Value(readAt.toUtc()),
    odometerM: Value(odometerM),
    note: Value(note),
    meterReset: Value(meterReset),
  );
}

class OdometerRepository {
  OdometerRepository(this._db, this._vehicles);

  final AppDatabase _db;
  final VehicleRepository _vehicles;

  Future<String> add(OdometerInput input) {
    return _db.transaction(() async {
      final row = await _db
          .into(_db.odometerReadings)
          .insertReturning(input.toCompanion());
      await _vehicles.refreshOdometer(input.vehicleId);
      return row.id;
    });
  }

  /// Replaces every field of a reading. Returns false when it is gone.
  Future<bool> update(String id, OdometerInput input) {
    return _db.transaction(() async {
      final before = await findById(id);
      if (before == null) return false;
      await (_db.update(_db.odometerReadings)..where((o) => o.id.equals(id)))
          .write(input.toCompanion().copyWith(updatedAt: Value(nowUtc())));
      await _vehicles.refreshOdometer(input.vehicleId);
      if (before.vehicleId != input.vehicleId) {
        await _vehicles.refreshOdometer(before.vehicleId);
      }
      return true;
    });
  }

  Future<Deletion?> delete(String id) {
    return _db.transaction(() async {
      final reading = await findById(id);
      if (reading == null) return null;
      final at = nowUtc();
      await _db.hideRows(_db.odometerReadings, (o) => o.id.equals(id), at);
      await _vehicles.refreshOdometer(reading.vehicleId);
      return Deletion(id: id, at: at);
    });
  }

  /// Undo for [delete].
  Future<void> restore(Deletion deletion) {
    return _db.transaction(() async {
      await _db.restoreRows(
        _db.odometerReadings,
        (o) => o.id.equals(deletion.id),
        deletion.at,
      );
      final reading = await findById(deletion.id);
      if (reading != null) await _vehicles.refreshOdometer(reading.vehicleId);
    });
  }

  Future<OdometerReading?> findById(String id) {
    final query = _db.select(_db.odometerReadings)
      ..where((o) => o.id.equals(id) & o.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  /// Newest first.
  Stream<List<OdometerReading>> watchForVehicle(String vehicleId) {
    final query = _db.select(_db.odometerReadings)
      ..where((o) => o.vehicleId.equals(vehicleId) & o.deletedAt.isNull())
      ..orderBy([
        (o) => OrderingTerm.desc(o.readAt),
        (o) => OrderingTerm.desc(o.odometerM),
      ]);
    return query.watch();
  }
}
