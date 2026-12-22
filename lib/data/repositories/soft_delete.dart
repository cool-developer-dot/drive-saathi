import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/tables.dart';

/// What one delete hid, so Undo brings back exactly those rows.
///
/// Every row a delete hides gets the same [at] time. Undo restores only rows
/// still marked with it, so a log deleted on its own earlier stays deleted
/// when its vehicle comes back.
class Deletion {
  const Deletion({required this.id, required this.at});

  /// The row the user deleted.
  final String id;

  /// The deleted-at time written on every row this delete hid.
  final DateTime at;
}

/// Soft delete and restore for any table with [SyncColumns]. Rows are never
/// removed, so a later cloud sync can pass the delete on to other devices.
extension SoftDeletes on AppDatabase {
  /// Marks the live rows matching [filter] as deleted at [at].
  Future<int> hideRows<T extends SyncColumns, D>(
    TableInfo<T, D> table,
    Expression<bool> Function(T t) filter,
    DateTime at,
  ) {
    return (update(
      table,
    )..where((t) => filter(t) & t.deletedAt.isNull())).write(
      RawValuesInsertable<D>({
        'deleted_at': Variable<DateTime>(at),
        'updated_at': Variable<DateTime>(at),
      }),
    );
  }

  /// Brings back the rows matching [filter] that were hidden at [at].
  Future<int> restoreRows<T extends SyncColumns, D>(
    TableInfo<T, D> table,
    Expression<bool> Function(T t) filter,
    DateTime at,
  ) {
    // isIn compares the exact stored time. equals would round it to a
    // millisecond, and bring back a log deleted in the same one.
    return (update(
      table,
    )..where((t) => filter(t) & t.deletedAt.isIn([at]))).write(
      RawValuesInsertable<D>({
        'deleted_at': const Variable<DateTime>(null),
        'updated_at': Variable<DateTime>(nowUtc()),
      }),
    );
  }
}
