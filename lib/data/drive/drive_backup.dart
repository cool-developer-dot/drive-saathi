import 'dart:io';

import 'package:drift/drift.dart' show ResultSetImplementation, Variable;
import 'package:flutter/foundation.dart';

import '../backup/backup_service.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/settings_store.dart';
import 'drive_storage.dart';

/// What the backup screen shows about Google Drive.
class DriveStatus {
  const DriveStatus({
    required this.isOn,
    this.lastBackup,
    this.account,
    this.needsPermission = false,
  });

  static const off = DriveStatus(isOn: false);

  final bool isOn;
  final DateTime? lastBackup;
  final String? account;

  /// The driver has to agree again before the next copy can be made.
  final bool needsPermission;
}

/// Copies the records to the driver's own Google Drive: once a week, and
/// sooner after many changes. Only after the driver turned it on.
class DriveBackup {
  DriveBackup({
    required this._db,
    required this._settings,
    required this._drive,
    required this._clock,
    Directory? workFolder,
  }) : _work = workFolder ?? Directory.systemTemp;

  // Facts about this phone and this Google account: never in a backup.
  static const onKey = 'drive.on';
  static const lastKey = 'drive.last';
  static const accountKey = 'drive.account';
  static const permissionKey = 'drive.needsPermission';

  static const every = Duration(days: 7);

  /// "Many changes": this many records added, changed or deleted.
  static const manyChanges = 20;
  static const soonest = Duration(days: 1);

  /// Older copies are deleted, so that a mistake can still be undone but the
  /// driver's Drive does not fill up.
  static const copiesKept = 5;

  final AppDatabase _db;
  final SettingsStore _settings;
  final DriveStorage _drive;
  final DateTime Function() _clock;
  final Directory _work;

  bool _running = false;

  bool get isTest => _drive.isTest;

  Future<DriveStatus> status() async {
    final settings = await _settings.readAll();
    final account = settings[accountKey];
    return DriveStatus(
      isOn: settings[onKey] == 'true',
      lastBackup: DateTime.tryParse(settings[lastKey] ?? ''),
      account: account == null || account.isEmpty ? null : account,
      needsPermission: settings[permissionKey] == 'true',
    );
  }

  /// Asks for the permission. False when the driver closed Google's screen.
  Future<bool> connect() async {
    if (!await _drive.connect()) return false;
    String? account;
    try {
      account = await _drive.account();
    } on DriveException {
      // Only nice to know.
    }
    await _settings.writeAll({
      onKey: 'true',
      accountKey: account ?? '',
      permissionKey: 'false',
    });
    return true;
  }

  /// Makes a copy now. Throws [DriveException] or a backup's own exception.
  Future<void> backUp() async {
    if (_running) return;
    _running = true;
    final folder = Directory('${_work.path}/drive_${rowIdGenerator.v4()}');
    try {
      final backups = BackupService(
        db: _db,
        folders: () async => BackupFolders(
          temporary: folder.path,
          private: '${folder.path}/none',
        ),
        clock: _clock,
      );
      // The moment before reading: a change while uploading counts for the
      // next copy.
      final now = _clock().toUtc();
      final file = await backups.create();
      await _drive.upload(file.path);
      await _settings.writeAll({
        lastKey: now.toIso8601String(),
        permissionKey: 'false',
      });
      await backups.markBackedUp();
      await _deleteOldCopies();
    } on DriveException catch (error) {
      if (error.problem == DriveProblem.notAllowed) {
        await _settings.writeAll({permissionKey: 'true'});
      }
      rethrow;
    } finally {
      _running = false;
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    }
  }

  Future<void> _deleteOldCopies() async {
    try {
      for (final old in (await _drive.list()).skip(copiesKept)) {
        await _drive.delete(old.id);
      }
    } on DriveException catch (error) {
      // The new copy is there. Tidying up happens again next time.
      debugPrint('DriveSaathi Drive, old copies: $error');
    }
  }

  /// Makes a copy if it is time. Never throws and never shows a screen.
  /// True when a copy was made.
  Future<bool> runIfDue() async {
    try {
      if (!await isDue()) return false;
      await backUp();
      return true;
    } on Object catch (error) {
      debugPrint('DriveSaathi Drive backup: $error');
      return false;
    }
  }

  Future<bool> isDue() async {
    final now = await status();
    if (!now.isOn || now.needsPermission) return false;
    // An empty app has nothing to keep, and must not push out good copies.
    if ((await _db.select(_db.vehicles).get()).every(
      (v) => v.deletedAt != null,
    )) {
      return false;
    }
    final last = now.lastBackup;
    if (last == null) return true;
    final age = _clock().toUtc().difference(last);
    // The phone's clock was set back.
    if (age.isNegative) return true;
    if (age < soonest) return false;
    return age >= every || await _changesSince(last) >= manyChanges;
  }

  Future<int> _changesSince(DateTime time) async {
    final tables = <ResultSetImplementation<dynamic, dynamic>>[
      _db.vehicles,
      _db.fuelLogs,
      _db.expenses,
      _db.serviceRecords,
      _db.odometerReadings,
      _db.reminders,
    ];
    // Times are stored as text, so they are compared as times, not letters.
    final counts = [
      for (final table in tables)
        '(SELECT COUNT(*) FROM ${table.entityName} '
            'WHERE julianday(updated_at) > julianday(?1))',
    ];
    final row = await _db
        .customSelect(
          'SELECT ${counts.join(' + ')} AS changes',
          variables: [Variable<DateTime>(time)],
          readsFrom: {...tables},
        )
        .getSingle();
    return row.read<int>('changes');
  }

  /// Newest first. Asks for the permission if there is none yet; null when
  /// the driver closed Google's screen.
  Future<List<DriveCopy>?> copies() async {
    try {
      return await _drive.list();
    } on DriveException catch (error) {
      if (error.problem != DriveProblem.notAllowed) rethrow;
    }
    if (!await _drive.connect()) return null;
    return _drive.list();
  }

  Future<void> download(DriveCopy copy, String path, {required int maxBytes}) =>
      _drive.download(copy.id, path, maxBytes: maxBytes);

  /// After records came back from [copy], which this phone now has.
  Future<void> turnOnAfterRestore(DriveCopy copy) async {
    String? account;
    try {
      account = await _drive.account();
    } on DriveException {
      // Only nice to know.
    }
    await _settings.writeAll({
      onKey: 'true',
      accountKey: account ?? '',
      permissionKey: 'false',
      lastKey: copy.madeAt.toIso8601String(),
    });
  }

  /// Stops making copies. With [deleteCopies] the ones in Google Drive go
  /// too, and the permission with them.
  Future<void> turnOff({required bool deleteCopies}) async {
    if (deleteCopies) {
      for (final copy in await _drive.list()) {
        await _drive.delete(copy.id);
      }
      await _drive.disconnect();
    }
    await _settings.writeAll({
      onKey: 'false',
      permissionKey: 'false',
      if (deleteCopies) ...{accountKey: '', lastKey: ''},
    });
  }
}
