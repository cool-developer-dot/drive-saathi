import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../db/app_database.dart';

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

  Future<String> add({
    required String name,
    required VehicleType type,
    required FuelType primaryFuel,
    String? plate,
    int odometerM = 0,
  }) async {
    final row = await _db
        .into(_db.vehicles)
        .insertReturning(
          VehiclesCompanion.insert(
            name: name,
            type: type,
            primaryFuel: primaryFuel,
            plate: Value(plate),
            odometerM: Value(odometerM),
          ),
        );
    return row.id;
  }

  /// Raises the stored odometer; a lower reading never overwrites a higher one.
  Future<void> raiseOdometer(String id, int odometerM) {
    return (_db.update(_db.vehicles)..where(
          (v) => v.id.equals(id) & v.odometerM.isSmallerThanValue(odometerM),
        ))
        .write(
          VehiclesCompanion(
            odometerM: Value(odometerM),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  Future<void> softDelete(String id) {
    final now = DateTime.now().toUtc();
    return (_db.update(_db.vehicles)..where((v) => v.id.equals(id))).write(
      VehiclesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
