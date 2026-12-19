import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../db/app_database.dart';
import 'vehicle_repository.dart';

class NewFuelLog {
  const NewFuelLog({
    required this.vehicleId,
    required this.filledAt,
    required this.odometerM,
    required this.fuelType,
    required this.quantityMilli,
    required this.unitPriceMilli,
    required this.totalMinor,
    required this.currency,
    required this.isFullTank,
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
}

class FuelLogRepository {
  FuelLogRepository(this._db, this._vehicles);

  final AppDatabase _db;
  final VehicleRepository _vehicles;

  /// Saves a fill-up and moves the vehicle's odometer forward.
  Future<String> add(NewFuelLog log) {
    return _db.transaction(() async {
      final row = await _db
          .into(_db.fuelLogs)
          .insertReturning(
            FuelLogsCompanion.insert(
              vehicleId: log.vehicleId,
              filledAt: log.filledAt.toUtc(),
              odometerM: log.odometerM,
              fuelType: log.fuelType,
              quantityMilli: log.quantityMilli,
              unitPriceMilli: log.unitPriceMilli,
              totalMinor: log.totalMinor,
              currency: log.currency,
              isFullTank: Value(log.isFullTank),
            ),
          );
      await _vehicles.raiseOdometer(log.vehicleId, log.odometerM);
      return row.id;
    });
  }

  /// The most recent price paid for [fuelType], used to pre-fill Add fuel.
  Future<int?> lastUnitPriceMilli(FuelType fuelType) async {
    final query = _db.select(_db.fuelLogs)
      ..where((f) => f.fuelType.equalsValue(fuelType) & f.deletedAt.isNull())
      ..orderBy([(f) => OrderingTerm.desc(f.filledAt)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row?.unitPriceMilli;
  }

  Stream<List<FuelLog>> watchForVehicle(String vehicleId) {
    final query = _db.select(_db.fuelLogs)
      ..where((f) => f.vehicleId.equals(vehicleId) & f.deletedAt.isNull())
      ..orderBy([(f) => OrderingTerm.desc(f.filledAt)]);
    return query.watch();
  }
}
