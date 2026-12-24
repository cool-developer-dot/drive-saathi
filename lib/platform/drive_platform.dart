import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';

import '../data/drive/drive_storage.dart';

// The only file that touches the driver's Google account.
//
// The app asks for one permission: its own hidden folder in Google Drive. It
// cannot see any other file, and there is no sign-in to the app itself.

/// Gives a short-lived key for the hidden folder.
abstract interface class DriveKeys {
  /// Null when the driver has not agreed yet.
  Future<String?> quiet();

  /// Shows Google's own screen. Null when the driver closed it.
  Future<String?> ask();

  /// [key] no longer works.
  Future<void> forget(String key);
}

class GoogleDriveKeys implements DriveKeys {
  static const _scopes = ['https://www.googleapis.com/auth/drive.appdata'];

  static Future<void>? _started;

  static Future<GoogleSignInAuthorizationClient> _client() async {
    try {
      await (_started ??= GoogleSignIn.instance.initialize());
    } on Object {
      _started = null;
      rethrow;
    }
    return GoogleSignIn.instance.authorizationClient;
  }

  @override
  Future<String?> quiet() async {
    final client = await _client();
    return (await client.authorizationForScopes(_scopes))?.accessToken;
  }

  @override
  Future<String?> ask() async {
    try {
      return (await (await _client()).authorizeScopes(_scopes)).accessToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> forget(String key) async =>
      (await _client()).clearAuthorizationToken(accessToken: key);
}

/// Google Drive's web interface, with only the calls a backup needs.
class GoogleDriveStorage implements DriveStorage {
  GoogleDriveStorage({
    DriveKeys? keys,
    Uri? api,
    Uri? accounts,
    this._limit = const Duration(minutes: 2),
  }) : _keys = keys ?? GoogleDriveKeys(),
       _api = api ?? Uri.https('www.googleapis.com'),
       _accounts = accounts ?? Uri.https('oauth2.googleapis.com');

  final DriveKeys _keys;
  final Uri _api;
  final Uri _accounts;
  final Duration _limit;

  static const _folder = 'appDataFolder';
  static const _zip = 'application/zip';

  @override
  bool get isTest => false;

  @override
  Future<bool> connect() => _guard(() async => await _keys.ask() != null);

  @override
  Future<String?> account() async {
    final json = await _json('GET', '/drive/v3/about', {
      'fields': 'user(emailAddress)',
    });
    final user = json['user'];
    return user is Map<String, dynamic>
        ? user['emailAddress'] as String?
        : null;
  }

  @override
  Future<List<DriveCopy>> list() async {
    final json = await _json('GET', '/drive/v3/files', {
      'spaces': _folder,
      'orderBy': 'createdTime desc',
      'pageSize': '100',
      'fields': 'files(id,createdTime)',
    });
    return [
      for (final file in json['files'] as List<dynamic>)
        if (file case {'id': final String id, 'createdTime': final String at})
          DriveCopy(id: id, madeAt: DateTime.parse(at).toUtc()),
    ];
  }

  /// First says what is coming, then sends the file to the address Google
  /// answers with.
  @override
  Future<void> upload(String path) => _withKey((client, key) async {
    final file = File(path);
    final size = file.lengthSync();
    final start = await client.openUrl(
      'POST',
      _at('/upload/drive/v3/files', {'uploadType': 'resumable'}),
    );
    _prepare(start, key);
    start.headers
      ..contentType = ContentType.json
      ..set('X-Upload-Content-Type', _zip)
      ..set('X-Upload-Content-Length', '$size');
    start.write(
      jsonEncode({
        'name': path.split('/').last,
        'parents': [_folder],
      }),
    );
    final answer = await start.close();
    await _check(answer);
    await answer.drain<void>();
    final address = Uri.parse(
      answer.headers.value(HttpHeaders.locationHeader) ?? '',
    );
    // The records go to Google and nowhere else, whatever the answer says.
    if (address.scheme != _api.scheme || address.host != _api.host) {
      throw const DriveException(DriveProblem.failed, 'unknown upload address');
    }
    final send = await client.openUrl('PUT', address);
    _prepare(send, key);
    send
      ..contentLength = size
      ..headers.contentType = ContentType.parse(_zip);
    await send.addStream(file.openRead());
    final done = await send.close();
    await _check(done);
    await done.drain<void>();
  });

  @override
  Future<void> download(String id, String path, {required int maxBytes}) =>
      _withKey((client, key) async {
        final request = await client.openUrl(
          'GET',
          _at('/drive/v3/files/${Uri.encodeComponent(id)}', {'alt': 'media'}),
        );
        _prepare(request, key);
        final answer = await request.close();
        await _check(answer);
        final file = File(path);
        final sink = file.openWrite();
        var size = 0;
        try {
          await for (final part in answer) {
            size += part.length;
            if (size > maxBytes) {
              throw const DriveException(DriveProblem.failed, 'too large');
            }
            sink.add(part);
          }
        } on Object {
          await sink.close();
          if (file.existsSync()) file.deleteSync();
          rethrow;
        }
        await sink.close();
      });

  @override
  Future<void> delete(String id) => _withKey((client, key) async {
    final request = await client.openUrl(
      'DELETE',
      _at('/drive/v3/files/${Uri.encodeComponent(id)}'),
    );
    _prepare(request, key);
    final answer = await request.close();
    // Already gone is as good as deleted.
    if (answer.statusCode != HttpStatus.notFound) await _check(answer);
    await answer.drain<void>();
  });

  @override
  Future<void> disconnect() => _withKey((client, key) async {
    final request = await client.openUrl('POST', _accounts.resolve('/revoke'));
    request
      ..followRedirects = false
      ..headers.contentType = ContentType(
        'application',
        'x-www-form-urlencoded',
      )
      ..write('token=${Uri.encodeQueryComponent(key)}');
    await (await request.close()).drain<void>();
    await _keys.forget(key);
  });

  Uri _at(String path, [Map<String, String>? query]) =>
      _api.replace(path: path, queryParameters: query);

  static void _prepare(HttpClientRequest request, String key) => request
    // The key must never follow to another address.
    ..followRedirects = false
    ..headers.set(HttpHeaders.authorizationHeader, 'Bearer $key');

  Future<Map<String, dynamic>> _json(
    String method,
    String path,
    Map<String, String> query,
  ) => _withKey((client, key) async {
    final request = await client.openUrl(method, _at(path, query));
    _prepare(request, key);
    final answer = await request.close();
    await _check(answer);
    final text = await answer.transform(utf8.decoder).join();
    return jsonDecode(text) as Map<String, dynamic>;
  });

  static Future<void> _check(HttpClientResponse answer) async {
    final status = answer.statusCode;
    if (status >= 200 && status < 300) return;
    final text = await answer.transform(utf8.decoder).join();
    if (status == HttpStatus.unauthorized) throw const _KeyRefused();
    throw DriveException(switch (status) {
      _ when text.contains('storageQuotaExceeded') => DriveProblem.full,
      _ when text.contains('insufficientPermissions') =>
        DriveProblem.notAllowed,
      _ => DriveProblem.failed,
    }, 'status $status');
  }

  /// Runs [action] with a working key. Google may refuse one that is still on
  /// the phone, so a second try gets a new one.
  Future<T> _withKey<T>(
    Future<T> Function(HttpClient client, String key) action,
  ) => _guard(() async {
    for (var tries = 0; ; tries++) {
      final key = await _keys.quiet();
      if (key == null) throw const DriveException(DriveProblem.notAllowed);
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 15);
      try {
        return await action(client, key).timeout(_limit);
      } on _KeyRefused {
        await _keys.forget(key);
        if (tries > 0) throw const DriveException(DriveProblem.notAllowed);
      } finally {
        client.close(force: true);
      }
    }
  });

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DriveException {
      rethrow;
    } on TimeoutException {
      throw const DriveException(DriveProblem.noInternet, 'too slow');
    } on FileSystemException {
      throw const DriveException(DriveProblem.failed, 'file');
    } on IOException catch (error) {
      throw DriveException(DriveProblem.noInternet, '${error.runtimeType}');
    } on GoogleSignInException catch (error) {
      throw DriveException(DriveProblem.failed, error.code.name);
    } on Object catch (error) {
      throw DriveException(DriveProblem.failed, '${error.runtimeType}');
    }
  }
}

class _KeyRefused implements Exception {
  const _KeyRefused();
}
