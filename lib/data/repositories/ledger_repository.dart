import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/mileage.dart';
import '../../domain/numbers.dart';
import '../../domain/odometer_timeline.dart';
import '../db/app_database.dart';
import 'history_repository.dart' show fillUpOf;

/// Reads the live logs of the live vehicles into a [Ledger] for the numbers
/// module. Nothing it works out is ever written back.
class LedgerRepository {
  LedgerRepository(this._db);

  final AppDatabase _db;

  /// Emits now and again after every change to a vehicle or log.
  Stream<Ledger> watch() async* {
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

  Future<Ledger> load() async {
    final vehicles =
        await (_db.select(_db.vehicles)
              ..where((v) => v.deletedAt.isNull())
              ..orderBy([
                (v) => OrderingTerm.asc(v.sortOrder),
                (v) => OrderingTerm.asc(v.createdAt),
              ]))
            .get();
    final live = {for (final v in vehicles) v.id};
    bool isLive(String vehicleId) => live.contains(vehicleId);

    final fuel =
        (await (_db.select(
          _db.fuelLogs,
        )..where((t) => t.deletedAt.isNull())).get()).where(
          (f) => isLive(f.vehicleId),
        );
    final expenses =
        (await (_db.select(
          _db.expenses,
        )..where((t) => t.deletedAt.isNull())).get()).where(
          (e) => isLive(e.vehicleId),
        );
    final services =
        (await (_db.select(
          _db.serviceRecords,
        )..where((t) => t.deletedAt.isNull())).get()).where(
          (s) => isLive(s.vehicleId),
        );
    final readings =
        (await (_db.select(
          _db.odometerReadings,
        )..where((t) => t.deletedAt.isNull())).get()).where(
          (r) => isLive(r.vehicleId),
        );

    final costs = <CostRecord>[
      for (final f in fuel)
        CostRecord(
          id: f.id,
          vehicleId: f.vehicleId,
          at: f.filledAt,
          amountMinor: f.totalMinor,
          currency: f.currency,
          source: CostSource.fuel,
        ),
      for (final e in expenses)
        CostRecord(
          id: e.id,
          vehicleId: e.vehicleId,
          at: e.occurredAt,
          amountMinor: e.amountMinor,
          currency: e.currency,
          source: CostSource.expense,
          category: e.category,
        ),
      for (final s in services)
        if (s.costMinor != null && s.currency != null)
          CostRecord(
            id: s.id,
            vehicleId: s.vehicleId,
            at: s.performedAt,
            amountMinor: s.costMinor!,
            currency: s.currency!,
            source: CostSource.service,
          ),
    ];

    final fillUps = <String, List<FillUp>>{};
    for (final f in fuel) {
      (fillUps[f.vehicleId] ??= []).add(fillUpOf(f));
    }

    final odometer = <String, List<OdometerPoint>>{};
    void point(
      String vehicleId,
      DateTime at,
      int? metres,
      String id, {
      bool reset = false,
    }) {
      if (metres == null) return;
      (odometer[vehicleId] ??= []).add(
        OdometerPoint(at: at, odometerM: metres, logId: id, meterReset: reset),
      );
    }

    for (final f in fuel) {
      point(f.vehicleId, f.filledAt, f.odometerM, f.id);
    }
    for (final e in expenses) {
      point(e.vehicleId, e.occurredAt, e.odometerM, e.id);
    }
    for (final s in services) {
      point(s.vehicleId, s.performedAt, s.odometerM, s.id);
    }
    for (final r in readings) {
      point(r.vehicleId, r.readAt, r.odometerM, r.id, reset: r.meterReset);
    }

    return Ledger(
      vehicleIds: [for (final v in vehicles) v.id],
      costs: costs,
      fillUps: fillUps,
      odometer: odometer,
      primaryUnits: {for (final v in vehicles) v.id: v.primaryFuel.unit},
    );
  }
}
