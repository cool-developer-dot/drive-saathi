import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'soft_delete.dart';
import 'vehicle_repository.dart';

/// A service as typed in the service form, used both to add and to edit.
/// Cost is optional; when it is given, so is its currency.
class ServiceInput {
  const ServiceInput({
    required this.vehicleId,
    required this.performedAt,
    required this.kind,
    this.odometerM,
    this.costMinor,
    this.currency,
    this.note,
  }) : assert(costMinor == null || currency != null, 'A cost needs a currency');

  final String vehicleId;
  final DateTime performedAt;
  final ServiceKind kind;
  final int? odometerM;
  final int? costMinor;
  final String? currency;
  final String? note;

  ServiceRecordsCompanion toCompanion() => ServiceRecordsCompanion(
    vehicleId: Value(vehicleId),
    performedAt: Value(performedAt.toUtc()),
    kind: Value(kind),
    odometerM: Value(odometerM),
    costMinor: Value(costMinor),
    currency: Value(costMinor == null ? null : currency),
    note: Value(note),
  );
}

class ServiceRepository {
  ServiceRepository(this._db, this._vehicles);

  final AppDatabase _db;
  final VehicleRepository _vehicles;

  /// Saves a new entry. With [meterReset], the driver confirmed that a
  /// lower odometer means the meter was replaced.
  Future<String> add(ServiceInput input, {bool meterReset = false}) {
    return _db.transaction(() async {
      final row = await _db
          .into(_db.serviceRecords)
          .insertReturning(input.toCompanion());
      if (meterReset && input.odometerM != null) {
        await _vehicles.markMeterReset(
          input.vehicleId,
          at: input.performedAt,
          odometerM: input.odometerM!,
        );
      }
      await _vehicles.refreshOdometer(input.vehicleId);
      return row.id;
    });
  }

  /// Replaces every field of a service. Returns false when it is gone.
  Future<bool> update(
    String id,
    ServiceInput input, {
    bool meterReset = false,
  }) {
    return _db.transaction(() async {
      final before = await findById(id);
      if (before == null) return false;
      await (_db.update(_db.serviceRecords)..where((s) => s.id.equals(id)))
          .write(input.toCompanion().copyWith(updatedAt: Value(nowUtc())));
      if (meterReset && input.odometerM != null) {
        await _vehicles.markMeterReset(
          input.vehicleId,
          at: input.performedAt,
          odometerM: input.odometerM!,
        );
      }
      await _vehicles.refreshOdometer(input.vehicleId);
      if (before.vehicleId != input.vehicleId) {
        await _vehicles.refreshOdometer(before.vehicleId);
      }
      return true;
    });
  }

  Future<Deletion?> delete(String id) {
    return _db.transaction(() async {
      final service = await findById(id);
      if (service == null) return null;
      final at = nowUtc();
      await _db.hideRows(_db.serviceRecords, (s) => s.id.equals(id), at);
      await _vehicles.refreshOdometer(service.vehicleId);
      return Deletion(id: id, at: at);
    });
  }

  /// Undo for [delete].
  Future<void> restore(Deletion deletion) {
    return _db.transaction(() async {
      await _db.restoreRows(
        _db.serviceRecords,
        (s) => s.id.equals(deletion.id),
        deletion.at,
      );
      final service = await findById(deletion.id);
      if (service != null) await _vehicles.refreshOdometer(service.vehicleId);
    });
  }

  Future<ServiceRecord?> findById(String id) {
    final query = _db.select(_db.serviceRecords)
      ..where((s) => s.id.equals(id) & s.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  /// Newest first.
  Stream<List<ServiceRecord>> watchForVehicle(String vehicleId) {
    final query = _db.select(_db.serviceRecords)
      ..where((s) => s.vehicleId.equals(vehicleId) & s.deletedAt.isNull())
      ..orderBy([(s) => OrderingTerm.desc(s.performedAt)]);
    return query.watch();
  }
}
