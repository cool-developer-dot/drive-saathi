import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import '../../app/app_version.dart';
import '../../domain/preferences.dart';
import '../alerts/alert_service.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'backup_database.dart';
import 'backup_format.dart';
import 'backup_zip.dart';

/// Settings keys the backup keeps on this phone. None goes into a file.
abstract final class BackupKeys {
  /// When a backup was last shared or saved, in UTC.
  static const lastBackup = 'backup.last';

  /// When the newest copy in the driver's own Google Drive was made. Empty
  /// after the copies were deleted.
  static const lastDriveCopy = 'drive.last';

  /// The safety copy behind "Undo restore", as JSON. Written in the same
  /// transaction as the restore, so it exists only if the restore happened.
  static const undo = 'backup.undo';
}

/// Where backups are made and safety copies kept.
class BackupFolders {
  const BackupFolders({required this.temporary, required this.private});

  /// Cleared freely, by the app and by Android.
  final String temporary;

  /// Kept, and left out of Android's own backup.
  final String private;
}

/// A checked backup, read into memory and ready to be restored.
class PreparedRestore {
  const PreparedRestore({
    required this.createdAt,
    required this.appVersion,
    required this.summary,
    required this.contents,
  });

  final DateTime createdAt;
  final String appVersion;
  final BackupSummary summary;
  final DatabaseContents contents;
}

/// The last restore, while it can still be undone.
class UndoableRestore {
  const UndoableRestore({required this.path, required this.at});

  final String path;
  final DateTime at;
}

/// Makes backup files, checks and restores them, and undoes a restore.
///
/// Every method throws [BackupException] on failure, and a failure never
/// changes the live data.
class BackupService {
  BackupService({
    required this.db,
    required this.folders,
    required this.clock,
    this.limits = const BackupLimits(),
  });

  final AppDatabase db;
  final Future<BackupFolders> Function() folders;
  final DateTime Function() clock;
  final BackupLimits limits;

  /// How long "Undo restore" is offered.
  static const undoFor = Duration(days: 7);

  /// Makes a backup of everything the driver can see. The file is in a
  /// temporary folder; call [clean] once it is shared or saved.
  Future<File> create() async {
    try {
      final folder = await _emptyFolder('backup');
      final copy = '${folder.path}/copy.sqlite';
      await BackupDatabase.snapshot(db, copy);
      final records = await BackupDatabase.keepOnlyVisible(
        copy,
        db.schemaVersion,
      );
      final now = clock();
      final zip = '${folder.path}/${backupFileName(now.toLocal())}';
      final createdAt = now.toUtc();
      final schema = db.schemaVersion;
      final limits = this.limits;
      await Isolate.run(() {
        BackupZip.pack(
          databasePath: copy,
          zipPath: zip,
          appVersion: appVersion,
          schemaVersion: schema,
          createdAt: createdAt,
          records: records,
          limits: limits,
        );
        // Read it back: a backup that cannot be opened is worse than none.
        BackupZip.unpack(
          zipPath: zip,
          databasePath: copy,
          currentSchema: schema,
          limits: limits,
        );
      });
      File(copy).deleteSync();
      return File(zip);
    } on Object catch (error) {
      await clean();
      throw BackupException.from(error);
    }
  }

  /// Checks the file at [path] and reads what it holds. Changes nothing.
  Future<PreparedRestore> prepare(String path) async {
    AppDatabase? opened;
    try {
      final folder = await _emptyFolder('restore');
      final copy = '${folder.path}/copy.sqlite';
      final schema = db.schemaVersion;
      final limits = this.limits;
      final manifest = await Isolate.run(
        () => BackupZip.unpack(
          zipPath: path,
          databasePath: copy,
          currentSchema: schema,
          limits: limits,
        ),
      );
      try {
        await BackupDatabase.check(copy, manifest, db);
        opened = BackupDatabase.openUpgraded(copy);
        await BackupDatabase.checkColumns(opened);
        return PreparedRestore(
          createdAt: manifest.createdAt,
          appVersion: manifest.appVersion,
          contents: await DatabaseContents.readFrom(opened),
          summary: await BackupSummary.of(opened),
        );
      } on Object catch (error) {
        throw BackupException.from(
          error,
          otherwise: BackupProblem.damagedRecords,
        );
      }
    } on Object catch (error) {
      throw BackupException.from(error);
    } finally {
      await opened?.close();
      await _deleteFolder('restore');
    }
  }

  /// What is on the phone now, which a restore would replace.
  Future<BackupSummary> current() => BackupSummary.of(db);

  /// Replaces everything on the phone with [backup], in one transaction:
  /// all of it happens or, whatever goes wrong, none of it.
  Future<void> restore(PreparedRestore backup) async {
    try {
      final undoFolder = await _undoFolder()
        ..createSync(recursive: true);
      final safety = '${undoFolder.path}/${rowIdGenerator.v4()}.sqlite';
      await BackupDatabase.snapshot(db, safety);
      try {
        await _replace(
          backup.contents,
          settings: [
            for (final row in backup.contents.settings)
              if (AppPreferences.storageKeys.contains(row.settingKey)) row,
          ],
          replacedKeys: _belongsToRecords,
          extra: {
            // A backup is only made after onboarding.
            AppPreferences.onboardingDoneKey: 'true',
            BackupKeys.undo: jsonEncode({
              'file': safety.split('/').last,
              'at': clock().toUtc().toIso8601String(),
            }),
          },
        );
      } on Object {
        _deleteQuietly(File(safety));
        rethrow;
      }
      _deleteUndoCopies(undoFolder, except: safety);
    } on Object catch (error) {
      throw BackupException.from(error);
    }
  }

  /// The last restore, if it can still be undone.
  Future<UndoableRestore?> undoable() async {
    final row = await (db.select(
      db.appSettings,
    )..where((s) => s.settingKey.equals(BackupKeys.undo))).getSingleOrNull();
    if (row == null) return null;
    try {
      final json = jsonDecode(row.settingValue) as Map<String, dynamic>;
      final at = DateTime.parse(json['at'] as String);
      final path = '${(await _undoFolder()).path}/${json['file']}';
      final age = clock().toUtc().difference(at);
      if (age > undoFor || !File(path).existsSync()) return null;
      return UndoableRestore(path: path, at: at);
    } on FormatException {
      return null;
    }
  }

  /// Brings back exactly what was on the phone before the last restore,
  /// deleted records and alert history included.
  Future<void> undo() async {
    AppDatabase? opened;
    try {
      final last = await undoable();
      if (last == null) {
        throw const BackupException(BackupProblem.failed, 'nothing to undo');
      }
      // Read a copy, so a failure leaves the safety copy as it was.
      final folder = await _emptyFolder('restore');
      final copy = '${folder.path}/copy.sqlite';
      File(last.path).copySync(copy);
      opened = BackupDatabase.openUpgraded(copy);
      final contents = await DatabaseContents.readFrom(opened);
      await _replace(
        contents,
        settings: [
          for (final row in contents.settings)
            if (_belongsToRecords(row.settingKey)) row,
        ],
        replacedKeys: (key) => _belongsToRecords(key) || key == BackupKeys.undo,
      );
      _deleteUndoCopies(await _undoFolder());
    } on Object catch (error) {
      throw BackupException.from(error);
    } finally {
      await opened?.close();
      await _deleteFolder('restore');
    }
  }

  /// The settings that go with the records. Everything else is a fact about
  /// this phone or a choice made on it, such as crash reports, Pro and Google
  /// Drive, and neither a restore nor its undo may change it.
  static bool _belongsToRecords(String key) =>
      AppPreferences.storageKeys.contains(key) || key == AlertKeys.kmAlerted;

  Future<void> _replace(
    DatabaseContents contents, {
    required List<AppSetting> settings,
    required bool Function(String key) replacedKeys,
    Map<String, String> extra = const {},
  }) => db.transaction(() async {
    // The first statement writes, so the lock is taken (or waited for) at
    // once and the background check cannot write in between.
    await db.replaceRecords(contents);

    final old = await db.select(db.appSettings).get();
    await (db.delete(db.appSettings)..where(
          (s) => s.settingKey.isIn([
            for (final row in old)
              if (replacedKeys(row.settingKey)) row.settingKey,
          ]),
        ))
        .go();
    await db.batch(
      (b) => b
        ..insertAll(db.appSettings, settings)
        ..insertAllOnConflictUpdate(db.appSettings, [
          for (final MapEntry(:key, :value) in {
            ...extra,
            // Tells a check that started on the old data to start again.
            AlertKeys.dataVersion: rowIdGenerator.v4(),
          }.entries)
            AppSettingsCompanion.insert(settingKey: key, settingValue: value),
        ]),
    );
  });

  /// The newest backup there is: shared, saved, or in Google Drive.
  Future<DateTime?> lastBackup() async {
    final rows =
        await (db.select(db.appSettings)..where(
              (s) => s.settingKey.isIn(const [
                BackupKeys.lastBackup,
                BackupKeys.lastDriveCopy,
              ]),
            ))
            .get();
    final times = [for (final row in rows) ?DateTime.tryParse(row.settingValue)]
      ..sort();
    return times.lastOrNull;
  }

  /// Remembers that a backup file was shared or saved just now.
  Future<void> markBackedUp() => db
      .into(db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          settingKey: BackupKeys.lastBackup,
          settingValue: clock().toUtc().toIso8601String(),
        ),
      );

  /// Deletes temporary files, and safety copies that can no longer be used:
  /// too old, or left by a restore that never finished. Never throws.
  Future<void> clean() async {
    try {
      for (final name in const ['backup', 'restore', 'picked']) {
        await _deleteFolder(name);
      }
      await _deleteOldShared();
      final last = await undoable();
      final copies = await _undoFolder();
      if (copies.existsSync()) _deleteUndoCopies(copies, except: last?.path);
    } on Object {
      // Tidying up must never stop the app; it runs again next time.
    }
  }

  /// The share sheet keeps its own copy of each file, which the chosen app
  /// may still be reading. A day later it is done.
  Future<void> _deleteOldShared() async {
    final folder = Directory('${(await folders()).temporary}/share_plus');
    if (!folder.existsSync()) return;
    final old = clock().subtract(const Duration(days: 1));
    for (final file in folder.listSync()) {
      if (file.statSync().modified.isBefore(old)) _deleteQuietly(file);
    }
  }

  Future<Directory> _undoFolder() async =>
      Directory('${(await folders()).private}/restore_undo');

  static void _deleteUndoCopies(Directory folder, {String? except}) {
    for (final file in folder.listSync()) {
      if (file.path != except) _deleteQuietly(file);
    }
  }

  static void _deleteQuietly(FileSystemEntity entity) {
    try {
      if (entity.existsSync()) entity.deleteSync(recursive: true);
    } on FileSystemException {
      // Tried again by the next clean().
    }
  }

  Future<Directory> _emptyFolder(String name) async {
    await _deleteFolder(name);
    final path = '${(await folders()).temporary}/$name';
    return Directory(path)..createSync(recursive: true);
  }

  Future<void> _deleteFolder(String name) async =>
      _deleteQuietly(Directory('${(await folders()).temporary}/$name'));
}
