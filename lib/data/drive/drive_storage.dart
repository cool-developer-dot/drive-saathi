import 'dart:io';

/// One backup file in the driver's Google Drive.
class DriveCopy {
  const DriveCopy({required this.id, required this.madeAt});

  final String id;
  final DateTime madeAt;
}

enum DriveProblem {
  noInternet,

  /// The driver has not agreed yet, or took the permission back.
  notAllowed,

  /// No space left in this Google account.
  full,
  failed,
}

class DriveException implements Exception {
  const DriveException(this.problem, [this.detail]);

  final DriveProblem problem;

  /// For the log only. Never holds a token or a file's contents.
  final String? detail;

  @override
  String toString() => 'DriveException(${problem.name}, $detail)';
}

/// The app's own hidden folder in the driver's Google Drive. Nobody else can
/// open it: not us, and not another app.
///
/// Everything but [connect] works without a screen, and throws
/// [DriveException] when it fails.
abstract interface class DriveStorage {
  /// True while copies stay on this phone; the screen then says so.
  bool get isTest;

  /// Lets the driver choose a Google account and agree. False when closed.
  Future<bool> connect();

  /// The chosen account, such as an email address.
  Future<String?> account();

  /// Newest first.
  Future<List<DriveCopy>> list();

  Future<void> upload(String path);

  /// Saves the copy [id] at [path]. Never more than [maxBytes].
  Future<void> download(String id, String path, {required int maxBytes});

  Future<void> delete(String id);

  /// Gives the permission back.
  Future<void> disconnect();
}

/// Stands in for Google Drive in tests, and in the dev app while no Google
/// project is set up. Keeps the copies in [folder].
class TestDriveStorage implements DriveStorage {
  TestDriveStorage(this.folder, {this.isTest = true});

  final Directory folder;

  @override
  final bool isTest;

  /// What the driver "does" with Google's screen.
  bool agrees = true;
  bool connected = false;
  int uploads = 0;

  /// Thrown by the next call instead.
  DriveProblem? failNext;

  void _check({bool needsPermission = true}) {
    if (failNext case final problem?) {
      failNext = null;
      throw DriveException(problem, 'test');
    }
    if (needsPermission && !connected && !isTest) {
      throw const DriveException(DriveProblem.notAllowed, 'test');
    }
  }

  @override
  Future<bool> connect() async {
    _check(needsPermission: false);
    if (agrees) connected = true;
    return agrees;
  }

  @override
  Future<String?> account() async {
    _check();
    return 'driver@example.com';
  }

  @override
  Future<List<DriveCopy>> list() async {
    _check();
    if (!folder.existsSync()) return const [];
    return [
      for (final file in folder.listSync().whereType<File>())
        DriveCopy(
          id: file.path.split('/').last,
          madeAt: DateTime.fromMillisecondsSinceEpoch(
            int.parse(file.path.split('/').last.split('_').first),
            isUtc: true,
          ),
        ),
    ]..sort((a, b) => b.id.compareTo(a.id));
  }

  @override
  Future<void> upload(String path) async {
    _check();
    folder.createSync(recursive: true);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final number = '${++uploads}'.padLeft(4, '0');
    File(path).copySync('${folder.path}/${now}_$number');
  }

  @override
  Future<void> download(String id, String path, {required int maxBytes}) async {
    _check();
    File('${folder.path}/$id').copySync(path);
  }

  @override
  Future<void> delete(String id) async {
    _check();
    File('${folder.path}/$id').deleteSync();
  }

  @override
  Future<void> disconnect() async => connected = false;
}
