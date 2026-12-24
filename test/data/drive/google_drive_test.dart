import 'dart:io';

import 'package:drive_saathi/data/drive/drive_storage.dart';
import 'package:drive_saathi/platform/drive_platform.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_drive_server.dart';

/// The real Drive code against a small server on this computer.
void main() {
  late FakeDriveServer server;
  late FakeDriveKeys keys;
  late GoogleDriveStorage drive;
  late Directory folder;

  setUp(() async {
    server = await FakeDriveServer.start();
    keys = FakeDriveKeys(key: 'key-1');
    drive = GoogleDriveStorage(
      keys: keys,
      api: server.address,
      accounts: server.address,
      limit: const Duration(seconds: 5),
    );
    folder = Directory.systemTemp.createTempSync('google_drive_test');
  });
  tearDown(() async {
    await server.stop();
    folder.deleteSync(recursive: true);
  });

  File file(String name, List<int> bytes) =>
      File('${folder.path}/$name')..writeAsBytesSync(bytes);

  Matcher problem(DriveProblem problem) => throwsA(
    isA<DriveException>().having((e) => e.problem, 'problem', problem),
  );

  test('a file comes back byte for byte', () async {
    final bytes = List.generate(300000, (i) => i * 7 % 256);
    await drive.upload(file('a.zip', bytes).path);
    final copy = (await drive.list()).single;
    expect(copy.madeAt, FakeDriveServer.madeAt(0));

    final back = '${folder.path}/back.zip';
    await drive.download(copy.id, back, maxBytes: 300000);
    expect(File(back).readAsBytesSync(), bytes);
    expect(await drive.account(), 'driver@example.com');

    await drive.delete(copy.id);
    expect(await drive.list(), isEmpty);
    // Deleting twice is fine.
    await drive.delete(copy.id);
  });

  test('the newest copy comes first', () async {
    for (var i = 0; i < 3; i++) {
      await drive.upload(file('$i.zip', [i]).path);
    }
    expect((await drive.list()).map((c) => c.id), ['f2', 'f1', 'f0']);
  });

  test('without permission nothing leaves the phone', () async {
    keys.key = null;
    await expectLater(drive.list(), problem(DriveProblem.notAllowed));
    await expectLater(
      drive.upload(file('a.zip', [1]).path),
      problem(DriveProblem.notAllowed),
    );
    expect(server.requests, isEmpty);
  });

  test('closing the Google screen is not an error', () async {
    keys
      ..key = null
      ..granted = null;
    expect(await drive.connect(), isFalse);
    keys.granted = 'key-1';
    expect(await drive.connect(), isTrue);
  });

  test('an old key is replaced once, without asking the driver', () async {
    keys
      ..key = 'old'
      ..granted = 'key-1';
    expect(await drive.list(), isEmpty);
    expect(keys.forgotten, ['old']);

    // Google keeps refusing: the driver took the permission back.
    keys
      ..key = 'old'
      ..granted = 'also refused';
    await expectLater(drive.list(), problem(DriveProblem.notAllowed));
  });

  test('each problem has its own name', () async {
    server.failNext = (403, '{"error": {"reason": "storageQuotaExceeded"}}');
    await expectLater(
      drive.upload(file('a.zip', [1]).path),
      problem(DriveProblem.full),
    );
    server.failNext = (403, '{"error": {"reason": "insufficientPermissions"}}');
    await expectLater(drive.list(), problem(DriveProblem.notAllowed));
    server.failNext = (503, 'busy');
    await expectLater(drive.list(), problem(DriveProblem.failed));
    server.failNext = (200, 'not json');
    await expectLater(drive.list(), problem(DriveProblem.failed));
    await server.stop();
    await expectLater(drive.list(), problem(DriveProblem.noInternet));
  });

  test('a file larger than a backup can be is stopped and removed', () async {
    await drive.upload(file('a.zip', List.filled(5000, 1)).path);
    final back = '${folder.path}/back.zip';
    await expectLater(
      drive.download('f0', back, maxBytes: 4999),
      problem(DriveProblem.failed),
    );
    expect(File(back).existsSync(), isFalse);
  });

  test('the records are only ever sent to Google', () async {
    final other = await FakeDriveServer.start();
    addTearDown(other.stop);
    server.uploadAddress = 'http://localhost:${other.address.port}/put';
    await expectLater(
      drive.upload(file('a.zip', [1]).path),
      problem(DriveProblem.failed),
    );
    expect(other.requests, isEmpty);
  });

  test('giving the permission back tells Google', () async {
    await drive.disconnect();
    expect(server.revoked, isTrue);
    expect(keys.forgotten, ['key-1']);
  });
}
