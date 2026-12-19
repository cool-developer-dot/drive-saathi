import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'soft_delete.dart';
import 'vehicle_repository.dart';

/// An expense as typed in the expense form, used both to add and to edit.
class ExpenseInput {
  const ExpenseInput({
    required this.vehicleId,
    required this.occurredAt,
    required this.category,
    required this.amountMinor,
    required this.currency,
    this.odometerM,
    this.note,
  });

  final String vehicleId;
  final DateTime occurredAt;
  final ExpenseCategory category;
  final int amountMinor;
  final String currency;
  final int? odometerM;
  final String? note;

  ExpensesCompanion toCompanion() => ExpensesCompanion(
    vehicleId: Value(vehicleId),
    occurredAt: Value(occurredAt.toUtc()),
    category: Value(category),
    amountMinor: Value(amountMinor),
    currency: Value(currency),
    odometerM: Value(odometerM),
    note: Value(note),
  );
}

class ExpenseRepository {
  ExpenseRepository(this._db, this._vehicles);

  final AppDatabase _db;
  final VehicleRepository _vehicles;

  /// Saves a new entry. With [meterReset], the driver confirmed that a
  /// lower odometer means the meter was replaced.
  Future<String> add(ExpenseInput input, {bool meterReset = false}) {
    return _db.transaction(() async {
      final row = await _db
          .into(_db.expenses)
          .insertReturning(input.toCompanion());
      if (meterReset && input.odometerM != null) {
        await _vehicles.markMeterReset(
          input.vehicleId,
          at: input.occurredAt,
          odometerM: input.odometerM!,
        );
      }
      await _vehicles.refreshOdometer(input.vehicleId);
      return row.id;
    });
  }

  /// Replaces every field of an expense. Returns false when it is gone.
  Future<bool> update(
    String id,
    ExpenseInput input, {
    bool meterReset = false,
  }) {
    return _db.transaction(() async {
      final before = await findById(id);
      if (before == null) return false;
      await (_db.update(_db.expenses)..where((e) => e.id.equals(id))).write(
        input.toCompanion().copyWith(updatedAt: Value(nowUtc())),
      );
      if (meterReset && input.odometerM != null) {
        await _vehicles.markMeterReset(
          input.vehicleId,
          at: input.occurredAt,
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
      final expense = await findById(id);
      if (expense == null) return null;
      final at = nowUtc();
      await _db.hideRows(_db.expenses, (e) => e.id.equals(id), at);
      await _vehicles.refreshOdometer(expense.vehicleId);
      return Deletion(id: id, at: at);
    });
  }

  /// Undo for [delete].
  Future<void> restore(Deletion deletion) {
    return _db.transaction(() async {
      await _db.restoreRows(
        _db.expenses,
        (e) => e.id.equals(deletion.id),
        deletion.at,
      );
      final expense = await findById(deletion.id);
      if (expense != null) await _vehicles.refreshOdometer(expense.vehicleId);
    });
  }

  Future<Expense?> findById(String id) {
    final query = _db.select(_db.expenses)
      ..where((e) => e.id.equals(id) & e.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  /// Newest first.
  Stream<List<Expense>> watchForVehicle(String vehicleId) {
    final query = _db.select(_db.expenses)
      ..where((e) => e.vehicleId.equals(vehicleId) & e.deletedAt.isNull())
      ..orderBy([(e) => OrderingTerm.desc(e.occurredAt)]);
    return query.watch();
  }
}
