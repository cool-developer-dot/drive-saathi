import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// dart:io has its own zlib decoder, which can unzip in pieces.
import 'package:archive/archive.dart' hide ZLibDecoder;

import 'backup_format.dart';

/// Writes and reads the zip around a backup. Everything here is plain file
/// work with no database, so it can run in its own isolate.
abstract final class BackupZip {
  static String hashOf(Uint8List bytes) => _hex(Sha256.of(bytes));

  /// Zips [databasePath] and its info file into [zipPath].
  static void pack({
    required String databasePath,
    required String zipPath,
    required String appVersion,
    required int schemaVersion,
    required DateTime createdAt,
    required Map<String, int> records,
    BackupLimits limits = const BackupLimits(),
  }) {
    final database = File(databasePath).readAsBytesSync();
    final manifest = BackupManifest(
      formatVersion: BackupManifest.currentFormat,
      appVersion: appVersion,
      schemaVersion: schemaVersion,
      createdAt: createdAt,
      records: records,
      sha256: hashOf(database),
    );
    final archive = Archive()
      ..add(
        ArchiveFile.bytes(
          BackupEntries.manifest,
          utf8.encode(manifest.encode()),
        ),
      )
      ..add(ArchiveFile.bytes(BackupEntries.database, database));
    final zip = ZipEncoder().encodeBytes(archive);
    // Never hand out a file that a restore would refuse.
    if (database.length > limits.databaseBytes ||
        zip.length > limits.zipBytes) {
      throw const BackupException(BackupProblem.tooLarge, 'own backup');
    }
    File(zipPath).writeAsBytesSync(zip, flush: true);
  }

  /// Checks [zipPath] as an untrusted file and writes only its database to
  /// [databasePath]. Nothing in the zip decides where a file goes, how much
  /// is unzipped, or how much memory is used.
  static BackupManifest unpack({
    required String zipPath,
    required String databasePath,
    required int currentSchema,
    BackupLimits limits = const BackupLimits(),
  }) {
    final file = File(zipPath);
    if (file.lengthSync() > limits.zipBytes) {
      throw const BackupException(BackupProblem.tooLarge, 'zipped');
    }
    final bytes = file.readAsBytesSync();
    final entries = _entriesOf(bytes);

    final infos = entries.where((e) => e.filename == BackupEntries.manifest);
    if (infos.isEmpty) {
      throw const BackupException(BackupProblem.notBackup, 'no info file');
    }
    final info = BytesBuilder();
    _inflate(bytes, infos.first, limits.manifestBytes, info.add);
    final BackupManifest manifest;
    try {
      manifest = BackupManifest.parse(utf8.decode(info.takeBytes()));
    } on FormatException {
      throw const BackupException(BackupProblem.notBackup, 'info: not text');
    }
    if (manifest.schemaVersion > currentSchema) {
      throw BackupException(
        BackupProblem.newerVersion,
        'schema ${manifest.schemaVersion}',
      );
    }

    // Exactly the two files, each once. This also refuses names with
    // folders or "..", since only these two names are allowed.
    final names = [for (final e in entries) e.filename]..sort();
    if (names.any(
          (n) => n != BackupEntries.manifest && n != BackupEntries.database,
        ) ||
        names.toSet().length != names.length) {
      throw BackupException(BackupProblem.unexpectedFiles, names.join(', '));
    }
    if (names.length != 2) {
      throw const BackupException(BackupProblem.damagedRecords, 'no database');
    }

    final database = entries.singleWhere(
      (e) => e.filename == BackupEntries.database,
    );
    final hash = Sha256();
    final out = File(databasePath).openSync(mode: FileMode.write);
    try {
      _inflate(bytes, database, limits.databaseBytes, (chunk) {
        hash.update(chunk, 0, chunk.length);
        out.writeFromSync(chunk);
      });
      out.flushSync();
    } finally {
      out.closeSync();
    }
    if (_hex(hash.digest()) != manifest.sha256.toLowerCase()) {
      throw const BackupException(BackupProblem.checksum, 'SHA-256');
    }
    return manifest;
  }

  /// The zip's list of files.
  static List<ZipFileHeader> _entriesOf(Uint8List bytes) {
    bool startsWith(int third, int fourth) =>
        bytes.length >= 4 &&
        bytes[0] == 0x50 &&
        bytes[1] == 0x4b &&
        bytes[2] == third &&
        bytes[3] == fourth;
    // An empty zip has only its closing record.
    if (startsWith(5, 6)) {
      throw const BackupException(BackupProblem.notBackup, 'empty zip');
    }
    if (!startsWith(3, 4)) {
      throw const BackupException(BackupProblem.notZip);
    }
    final directory = ZipDirectory();
    final List<ZipFileHeader> entries;
    try {
      entries = directory
          .headers(InputMemoryStream(bytes), files: false)
          .toList();
    } on Object catch (error) {
      throw BackupException(BackupProblem.cutOff, 'directory: $error');
    }
    // The list is at the very end, so a cut-off file has none.
    if (directory.filePosition < 0 || entries.isEmpty) {
      throw const BackupException(BackupProblem.cutOff, 'no directory');
    }
    return entries;
  }

  /// Unzips [entry] piece by piece into [add], stopping at [limit] bytes
  /// whatever size the zip claims.
  static void _inflate(
    Uint8List zip,
    ZipFileHeader entry,
    int limit,
    void Function(Uint8List chunk) add,
  ) {
    const encrypted = 0x1;
    if (entry.generalPurposeBitFlag & encrypted != 0) {
      throw const BackupException(BackupProblem.damagedRecords, 'encrypted');
    }

    const headerSize = 30;
    final start = entry.localHeaderOffset;
    if (start < 0 || start + headerSize > zip.length) {
      throw const BackupException(BackupProblem.cutOff, 'entry start');
    }
    final header = ByteData.sublistView(zip, start, start + headerSize);
    if (header.getUint32(0, Endian.little) != ZipFile.zipSignature) {
      throw const BackupException(BackupProblem.checksum, 'entry header');
    }
    final from =
        start +
        headerSize +
        header.getUint16(26, Endian.little) +
        header.getUint16(28, Endian.little);
    final to = from + entry.compressedSize;
    if (entry.compressedSize < 0 || to > zip.length) {
      throw const BackupException(BackupProblem.cutOff, 'entry end');
    }

    var size = 0;
    var crc = 0;
    void take(List<int> data) {
      size += data.length;
      if (size > limit) {
        throw BackupException(BackupProblem.tooLarge, entry.filename);
      }
      final chunk = data is Uint8List ? data : Uint8List.fromList(data);
      crc = getCrc32(chunk, crc);
      add(chunk);
    }

    const step = 16 * 1024;
    void feed(void Function(Uint8List piece) use) {
      for (var at = from; at < to; at += step) {
        use(Uint8List.sublistView(zip, at, at + step < to ? at + step : to));
      }
    }

    switch (entry.compressionMethod) {
      case ZipFile.zipCompressionStore:
        feed(take);
      case ZipFile.zipCompressionDeflate:
        final input = ZLibDecoder(raw: true)
            .startChunkedConversion(_CallbackSink(take));
        try {
          feed(input.add);
          input.close();
        } on FormatException catch (error) {
          throw BackupException(BackupProblem.checksum, 'inflate: $error');
        }
      default:
        throw BackupException(
          BackupProblem.damagedRecords,
          'method ${entry.compressionMethod}',
        );
    }
    if (size != entry.uncompressedSize || crc != entry.crc32) {
      throw const BackupException(BackupProblem.checksum, 'CRC or size');
    }
  }

  static String _hex(Uint8List bytes) =>
      [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
}

class _CallbackSink implements Sink<List<int>> {
  _CallbackSink(this._add);

  final void Function(List<int>) _add;

  @override
  void add(List<int> data) => _add(data);

  @override
  void close() {}
}
