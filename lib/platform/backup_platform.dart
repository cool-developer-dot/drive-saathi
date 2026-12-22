import 'dart:io';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data/backup/backup_format.dart';
import '../data/backup/backup_service.dart';

/// The phone's share sheet and file picker, behind an interface so tests
/// can use backups without a phone.
///
/// Files that come in are copies in the app's temporary folder, never
/// larger than the limit asked for. Failures are [BackupException]s.
abstract interface class BackupPlatform {
  Future<BackupFolders> folders();

  /// Shows the share sheet for the file at [path]. False when the driver
  /// closed it without choosing an app.
  Future<bool> share(String path);

  /// Asks where to save the file at [path]. False when cancelled.
  Future<bool> save(String path, {required String name});

  /// Whether this phone's picker selects a zip only by pressing and holding
  /// it. The driver has to be told; nobody would guess.
  Future<bool> picksByHolding();

  /// Asks for a file. Null when cancelled.
  Future<String?> pick({required int maxBytes});

  /// The file another app opened with this one, once. Null when none.
  Future<String?> takeOpened({required int maxBytes});

  /// [onOpened] is called when such a file arrives while the app runs.
  void listen(VoidCallback onOpened);
}

/// Talks to BackupFiles.kt, and to share_plus for the share sheet.
class AndroidBackupPlatform implements BackupPlatform {
  const AndroidBackupPlatform();

  static const _channel = MethodChannel('com.drivesaathi.app/backup');

  @override
  Future<BackupFolders> folders() async {
    final paths = await _channel.invokeMapMethod<String, String>('directories');
    return BackupFolders(
      temporary: paths!['cache']!,
      private: paths['noBackup']!,
    );
  }

  @override
  Future<bool> share(String path) async {
    final result = await SharePlus.instance.share(
      ShareParams(files: [XFile(path, mimeType: 'application/zip')]),
    );
    return result.status == ShareResultStatus.success;
  }

  @override
  Future<bool> save(String path, {required String name}) => _call(
    () async =>
        await _channel.invokeMethod<bool>('save', {
          'path': path,
          'name': name,
        }) ??
        false,
  );

  @override
  Future<bool> picksByHolding() async =>
      await _channel.invokeMethod<bool>('picksByHolding') ?? false;

  @override
  Future<String?> pick({required int maxBytes}) =>
      _call(() => _channel.invokeMethod('pick', {'maxBytes': maxBytes}));

  @override
  Future<String?> takeOpened({required int maxBytes}) =>
      _call(() => _channel.invokeMethod('takeOpened', {'maxBytes': maxBytes}));

  @override
  void listen(VoidCallback onOpened) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'opened') onOpened();
      });

  static Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (error) {
      throw BackupException(
        BackupProblem.values.asNameMap()[error.code] ?? BackupProblem.failed,
        error.message,
      );
    }
  }
}

/// Stands in for the phone in tests and previews.
class FakeBackupPlatform implements BackupPlatform {
  FakeBackupPlatform([this.root]);

  /// Where files go. Without it, only screens that touch no file work.
  final Directory? root;

  /// What the driver "does" with each sheet or picker.
  bool shareAnswer = true;
  bool saveAnswer = true;
  String? pickAnswer;
  bool holdToPick = false;

  /// Thrown by the next picker instead.
  BackupException? problem;

  final shared = <String>[];
  final saved = <String>[];
  String? _opened;
  int _copies = 0;
  VoidCallback? _onOpened;

  /// Opens the file at [path] with this app, as WhatsApp would.
  void openWith(String path) {
    _opened = path;
    _onOpened?.call();
  }

  @override
  Future<BackupFolders> folders() async {
    final base = root?.path ?? '${Directory.systemTemp.path}/no_backups';
    return BackupFolders(temporary: '$base/cache', private: '$base/private');
  }

  @override
  Future<bool> share(String path) async {
    _throwProblem();
    if (shareAnswer) shared.add(_keep(path));
    return shareAnswer;
  }

  @override
  Future<bool> save(String path, {required String name}) async {
    _throwProblem();
    if (saveAnswer) saved.add(_keep(path));
    return saveAnswer;
  }

  @override
  Future<bool> picksByHolding() async => holdToPick;

  @override
  Future<String?> pick({required int maxBytes}) async {
    _throwProblem();
    return _copyIn(pickAnswer);
  }

  @override
  Future<String?> takeOpened({required int maxBytes}) async {
    final path = _opened;
    _opened = null;
    return _copyIn(path);
  }

  @override
  void listen(VoidCallback onOpened) => _onOpened = onOpened;

  void _throwProblem() {
    final now = problem;
    problem = null;
    if (now != null) throw now;
  }

  /// The app deletes its own copy afterwards, as on a phone.
  String _keep(String path) =>
      File(path).copySync('${root!.path}/${path.split('/').last}').path;

  String? _copyIn(String? path) {
    if (path == null) return null;
    final folder = Directory('${root!.path}/cache/picked')
      ..createSync(recursive: true);
    return File(path).copySync('${folder.path}/file${++_copies}.zip').path;
  }
}
