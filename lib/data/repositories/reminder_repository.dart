import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/reminders.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'soft_delete.dart';

/// A reminder as typed in the reminder form, used both to add and to edit.
class ReminderInput {
  const ReminderInput({
    required this.vehicleId,
    required this.kind,
    this.customTitle,
    this.dueDate,
    this.dueOdometerM,
    this.repeatDays,
    this.repeatDistanceM,
    this.isEnabled = true,
  });

  final String vehicleId;
  final ReminderKind kind;
  final String? customTitle;

  /// A calendar day as [ReminderRules.day] gives it.
  final DateTime? dueDate;
  final int? dueOdometerM;
  final int? repeatDays;
  final int? repeatDistanceM;
  final bool isEnabled;

  RemindersCompanion toCompanion() => RemindersCompanion(
    vehicleId: Value(vehicleId),
    kind: Value(kind),
    customTitle: Value(
      kind == ReminderKind.custom ? _blankToNull(customTitle) : null,
    ),
    dueAt: Value(dueDate == null ? null : ReminderRules.day(dueDate!)),
    dueOdometerM: Value(dueOdometerM),
    repeatDays: Value(repeatDays),
    repeatDistanceM: Value(repeatDistanceM),
    isEnabled: Value(isEnabled),
  );
}

/// What a "mark as done" changed, so Undo can put it back.
class DoneUndo {
  const DoneUndo(this.before);

  final Reminder before;
}

extension ReminderRowInfo on Reminder {
  ReminderInfo get info => ReminderInfo(
    id: id,
    vehicleId: vehicleId,
    kind: kind,
    createdAt: createdAt,
    customTitle: customTitle,
    dueDate: dueAt,
    dueOdometerM: dueOdometerM,
    repeatDays: repeatDays,
    repeatDistanceM: repeatDistanceM,
    isEnabled: isEnabled,
    lastDoneAt: lastDoneAt,
    lastDoneOdometerM: lastDoneOdometerM,
  );
}

class ReminderRepository {
  ReminderRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$RemindersTable, Reminder> _live() {
    return _db.select(_db.reminders)
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm(expression: r.createdAt)]);
  }

  /// Every live reminder of every live vehicle, oldest first.
  Stream<List<Reminder>> watchAll() => _live().watch();

  Future<List<Reminder>> all() => _live().get();

  Future<Reminder?> findById(String id) {
    final query = _db.select(_db.reminders)
      ..where((r) => r.id.equals(id) & r.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  Future<String> add(ReminderInput input) async {
    final row = await _db
        .into(_db.reminders)
        .insertReturning(input.toCompanion());
    return row.id;
  }

  /// Replaces every field the form shows. Returns false when it is gone.
  Future<bool> update(String id, ReminderInput input) async {
    final changed =
        await (_db.update(_db.reminders)
              ..where((r) => r.id.equals(id) & r.deletedAt.isNull()))
            .write(input.toCompanion().copyWith(updatedAt: Value(nowUtc())));
    return changed > 0;
  }

  /// Sets the date of a reminder saved without one (insurance and tax
  /// from onboarding).
  Future<bool> setDueDate(String id, DateTime day) async {
    final changed =
        await (_db.update(
          _db.reminders,
        )..where((r) => r.id.equals(id) & r.deletedAt.isNull())).write(
          RemindersCompanion(
            dueAt: Value(ReminderRules.day(day)),
            updatedAt: Value(nowUtc()),
          ),
        );
    return changed > 0;
  }

  /// Saves when it was done and moves the due date and km on, counting
  /// from [doneDay] and [odometerM].
  Future<DoneUndo?> markDone(
    String id, {
    required DateTime doneDay,
    required int? odometerM,
  }) {
    return _db.transaction(() async {
      final before = await findById(id);
      if (before == null) return null;
      final day = ReminderRules.day(doneDay);
      final next = ReminderRules.nextDue(
        before.info,
        doneDay: day,
        doneOdometerM: odometerM,
      );
      await (_db.update(_db.reminders)..where((r) => r.id.equals(id))).write(
        RemindersCompanion(
          lastDoneAt: Value(day),
          lastDoneOdometerM: Value(odometerM),
          dueAt: Value(next.dueDate),
          dueOdometerM: Value(next.dueOdometerM),
          updatedAt: Value(nowUtc()),
        ),
      );
      return DoneUndo(before);
    });
  }

  /// Undo for [markDone].
  Future<void> undoDone(DoneUndo undo) async {
    final b = undo.before;
    await (_db.update(_db.reminders)..where((r) => r.id.equals(b.id))).write(
      RemindersCompanion(
        lastDoneAt: Value(b.lastDoneAt),
        lastDoneOdometerM: Value(b.lastDoneOdometerM),
        dueAt: Value(b.dueAt),
        dueOdometerM: Value(b.dueOdometerM),
        updatedAt: Value(nowUtc()),
      ),
    );
  }

  Future<Deletion?> delete(String id) {
    return _db.transaction(() async {
      if (await findById(id) == null) return null;
      final at = nowUtc();
      await _db.hideRows(_db.reminders, (r) => r.id.equals(id), at);
      return Deletion(id: id, at: at);
    });
  }

  /// Undo for [delete].
  Future<void> restore(Deletion deletion) => _db.restoreRows(
    _db.reminders,
    (r) => r.id.equals(deletion.id),
    deletion.at,
  );
}

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
