import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/odometer_timeline.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'soft_delete.dart';

/// The vehicle fields a driver can type in. The odometer is only asked for
/// when a vehicle is added; after that it moves with the logs.
class VehicleInput {
  const VehicleInput({
    required this.name,
    required this.type,
    required this.primaryFuel,
    this.plate,
  });

  final String name;
  final VehicleType type;
  final FuelType primaryFuel;
  final String? plate;
}

class VehicleRepository {
  VehicleRepository(this._db);

  final AppDatabase _db;

  Stream<List<Vehicle>> watchActive() {
    final query = _db.select(_db.vehicles)
      ..where((v) => v.deletedAt.isNull())
      ..orderBy([
        (v) => OrderingTerm(expression: v.sortOrder),
        (v) => OrderingTerm(expression: v.createdAt),
      ]);
    return query.watch();
  }

  Future<Vehicle?> findById(String id) {
    final query = _db.select(_db.vehicles)
      ..where((v) => v.id.equals(id) & v.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  /// Saves a vehicle and its starting odometer reading together.
  Future<String> add(VehicleInput input, {required int odometerM}) {
    return _db.transaction(() async {
      final now = nowUtc();
      final row = await _db
          .into(_db.vehicles)
          .insertReturning(
            VehiclesCompanion.insert(
              name: input.name.trim(),
              type: input.type,
              primaryFuel: input.primaryFuel,
              plate: Value(_blankToNull(input.plate)),
              odometerM: Value(odometerM),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await _db
          .into(_db.odometerReadings)
          .insert(
            OdometerReadingsCompanion.insert(
              vehicleId: row.id,
              readAt: now,
              odometerM: odometerM,
            ),
          );
      return row.id;
    });
  }

  /// Changes name, type, plate and main fuel. Returns false when the
  /// vehicle is gone or deleted.
  Future<bool> update(String id, VehicleInput input) async {
    final changed =
        await (_db.update(
          _db.vehicles,
        )..where((v) => v.id.equals(id) & v.deletedAt.isNull())).write(
          VehiclesCompanion(
            name: Value(input.name.trim()),
            type: Value(input.type),
            primaryFuel: Value(input.primaryFuel),
            plate: Value(_blankToNull(input.plate)),
            updatedAt: Value(nowUtc()),
          ),
        );
    return changed > 0;
  }

  /// Hides the vehicle together with its logs and reminders. They all share
  /// one deleted-at time, so [restore] brings back exactly this set.
  Future<Deletion> delete(String id) {
    return _db.transaction(() async {
      final at = nowUtc();
      await _db.hideRows(_db.vehicles, (v) => v.id.equals(id), at);
      await _db.hideRows(_db.fuelLogs, (t) => t.vehicleId.equals(id), at);
      await _db.hideRows(_db.expenses, (t) => t.vehicleId.equals(id), at);
      await _db.hideRows(_db.serviceRecords, (t) => t.vehicleId.equals(id), at);
      await _db.hideRows(
        _db.odometerReadings,
        (t) => t.vehicleId.equals(id),
        at,
      );
      await _db.hideRows(_db.reminders, (t) => t.vehicleId.equals(id), at);
      return Deletion(id: id, at: at);
    });
  }

  /// Undo for [delete].
  Future<void> restore(Deletion deletion) {
    final id = deletion.id;
    final at = deletion.at;
    return _db.transaction(() async {
      await _db.restoreRows(_db.vehicles, (v) => v.id.equals(id), at);
      await _db.restoreRows(_db.fuelLogs, (t) => t.vehicleId.equals(id), at);
      await _db.restoreRows(_db.expenses, (t) => t.vehicleId.equals(id), at);
      await _db.restoreRows(
        _db.serviceRecords,
        (t) => t.vehicleId.equals(id),
        at,
      );
      await _db.restoreRows(
        _db.odometerReadings,
        (t) => t.vehicleId.equals(id),
        at,
      );
      await _db.restoreRows(_db.reminders, (t) => t.vehicleId.equals(id), at);
    });
  }

  /// The reading saved with the vehicle when it was added: dated at the
  /// moment the vehicle was created. Null if the driver deleted it.
  Future<OdometerReading?> startingReading(String vehicleId) async {
    final vehicle = await findById(vehicleId);
    if (vehicle == null) return null;
    final query = _db.select(_db.odometerReadings)
      ..where(
        (r) =>
            r.vehicleId.equals(vehicleId) &
            r.readAt.equals(vehicle.createdAt) &
            r.deletedAt.isNull(),
      )
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Corrects the odometer the vehicle was added with.
  Future<void> setStartingOdometer(String vehicleId, int odometerM) {
    return _db.transaction(() async {
      final vehicle = await findById(vehicleId);
      if (vehicle == null) return;
      final reading = await startingReading(vehicleId);
      if (reading == null) {
        await _db
            .into(_db.odometerReadings)
            .insert(
              OdometerReadingsCompanion.insert(
                vehicleId: vehicleId,
                readAt: vehicle.createdAt,
                odometerM: odometerM,
              ),
            );
      } else if (reading.odometerM != odometerM) {
        await (_db.update(
          _db.odometerReadings,
        )..where((r) => r.id.equals(reading.id))).write(
          OdometerReadingsCompanion(
            odometerM: Value(odometerM),
            updatedAt: Value(nowUtc()),
          ),
        );
      }
      await refreshOdometer(vehicleId);
    });
  }

  /// Every odometer value in the vehicle's live logs, for warnings,
  /// pre-filling and the vehicle's own odometer.
  Future<OdometerTimeline> timeline(String vehicleId) async {
    final rows = await _db
        .customSelect(
          'SELECT id, filled_at AS at, odometer_m, 0 AS meter_reset '
          'FROM fuel_logs WHERE vehicle_id = ?1 AND deleted_at IS NULL '
          'UNION ALL SELECT id, read_at, odometer_m, meter_reset '
          'FROM odometer_readings WHERE vehicle_id = ?1 AND deleted_at IS NULL '
          'UNION ALL SELECT id, performed_at, odometer_m, 0 '
          'FROM service_records WHERE vehicle_id = ?1 AND deleted_at IS NULL '
          'AND odometer_m IS NOT NULL '
          'UNION ALL SELECT id, occurred_at, odometer_m, 0 '
          'FROM expenses WHERE vehicle_id = ?1 AND deleted_at IS NULL '
          'AND odometer_m IS NOT NULL',
          variables: [Variable<String>(vehicleId)],
          readsFrom: {
            _db.fuelLogs,
            _db.odometerReadings,
            _db.serviceRecords,
            _db.expenses,
          },
        )
        .get();
    return OdometerTimeline([
      for (final row in rows)
        OdometerPoint(
          logId: row.read<String>('id'),
          at: row.read<DateTime>('at'),
          odometerM: row.read<int>('odometer_m'),
          meterReset: row.read<bool>('meter_reset'),
        ),
    ]);
  }

  /// Sets the vehicle's odometer to the highest value since its last meter
  /// reset. Run after every change to a log, so an edited or deleted typo
  /// stops counting. With no values left, the odometer stays as it is.
  Future<void> refreshOdometer(String vehicleId) async {
    final current = (await timeline(vehicleId)).current;
    if (current == null) return;
    await (_db.update(_db.vehicles)..where(
          (v) => v.id.equals(vehicleId) & v.odometerM.isNotValue(current),
        ))
        .write(
          VehiclesCompanion(
            odometerM: Value(current),
            updatedAt: Value(nowUtc()),
          ),
        );
  }

  /// Records that the meter was replaced and now shows [odometerM]. Called
  /// with a log saved at the same moment, after the driver confirms.
  Future<void> markMeterReset(
    String vehicleId, {
    required DateTime at,
    required int odometerM,
  }) {
    return _db
        .into(_db.odometerReadings)
        .insert(
          OdometerReadingsCompanion.insert(
            vehicleId: vehicleId,
            readAt: at.toUtc(),
            odometerM: odometerM,
            meterReset: const Value(true),
          ),
        );
  }
}

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
