import 'dart:convert';
import 'dart:io';

/// Why a backup could not be made, opened or restored. Each has its own
/// message on screen, and in every case the data on the phone is unchanged.
enum BackupProblem {
  /// The phone would not let the app read the chosen file.
  unreadable,

  /// Not a zip file at all.
  notZip,

  /// The end of the file is missing.
  cutOff,

  /// A zip file, but not one made by this app.
  notBackup,

  /// Made by a newer version of the app.
  newerVersion,

  /// Bigger than any real backup, zipped or unzipped.
  tooLarge,

  /// Holds files a backup never has.
  unexpectedFiles,

  /// The checksum does not match: the file changed after it was made.
  checksum,

  /// The records inside are damaged or do not add up.
  damagedRecords,

  /// The phone's storage is full.
  noSpace,

  /// Something else stopped it.
  failed,
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.detail]);

  /// Finds the reason in any error from the file system or the database.
  factory BackupException.from(
    Object error, {
    BackupProblem otherwise = BackupProblem.failed,
  }) {
    if (error is BackupException) return error;
    const enospc = 28;
    // SQLite reports a full disk as error 13. It arrives as text because
    // the database runs in another isolate, which wraps its errors.
    final full =
        (error is FileSystemException && error.osError?.errorCode == enospc) ||
        error.toString().contains('SqliteException(13)');
    return BackupException(full ? BackupProblem.noSpace : otherwise, '$error');
  }

  final BackupProblem problem;

  /// For the log only; never shown.
  final String? detail;

  @override
  String toString() => 'BackupException(${problem.name}, $detail)';
}

/// The largest files accepted. A driver with 20 years of daily logs stays
/// far below both; anything bigger is not a real backup.
class BackupLimits {
  const BackupLimits({
    this.zipBytes = 25 * _mb,
    this.databaseBytes = 60 * _mb,
    this.manifestBytes = 64 * 1024,
  });

  static const _mb = 1024 * 1024;

  final int zipBytes;
  final int databaseBytes;
  final int manifestBytes;
}

/// The info file inside every backup.
class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.appVersion,
    required this.schemaVersion,
    required this.createdAt,
    required this.records,
    required this.sha256,
  });

  /// Throws [BackupException] when [text] is not a backup's info file.
  factory BackupManifest.parse(String text) {
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupException(BackupProblem.notBackup, 'info: not JSON');
    }
    if (json is! Map<String, dynamic> || json['kind'] != kind) {
      throw const BackupException(BackupProblem.notBackup, 'info: not ours');
    }
    final format = json['formatVersion'];
    // Checked before the rest, which a newer format may have changed.
    if (format is int && format > currentFormat) {
      throw BackupException(BackupProblem.newerVersion, 'format $format');
    }
    final app = json['appVersion'];
    final schema = json['schemaVersion'];
    final created = DateTime.tryParse('${json['createdAt']}');
    final records = json['records'];
    final sha = json['sha256'];
    if (format is! int ||
        format < 1 ||
        app is! String ||
        schema is! int ||
        schema < 1 ||
        created == null ||
        records is! Map<String, dynamic> ||
        records.values.any((n) => n is! int || n < 0) ||
        sha is! String) {
      throw const BackupException(
        BackupProblem.damagedRecords,
        'info: missing or wrong fields',
      );
    }
    return BackupManifest(
      formatVersion: format,
      appVersion: app,
      schemaVersion: schema,
      createdAt: created.toUtc(),
      records: records.cast<String, int>(),
      sha256: sha,
    );
  }

  static const kind = 'drivesaathi-backup';
  static const currentFormat = 1;

  final int formatVersion;
  final String appVersion;
  final int schemaVersion;
  final DateTime createdAt;

  /// Table name → number of rows.
  final Map<String, int> records;

  /// Of the database file, in lower-case hex.
  final String sha256;

  String encode() => const JsonEncoder.withIndent('  ').convert({
    'kind': kind,
    'formatVersion': formatVersion,
    'appVersion': appVersion,
    'schemaVersion': schemaVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'records': records,
    'sha256': sha256,
  });
}

/// The only two files a backup holds.
abstract final class BackupEntries {
  static const manifest = 'manifest.json';
  static const database = 'drive_saathi.sqlite';
}

/// "DriveSaathi-2026-12-22.zip". Always Western digits, so the name sorts
/// and reads the same on every phone.
String backupFileName(DateTime localDay) {
  String two(int n) => n.toString().padLeft(2, '0');
  final year = localDay.year.toString().padLeft(4, '0');
  return 'DriveSaathi-$year-${two(localDay.month)}-${two(localDay.day)}.zip';
}
