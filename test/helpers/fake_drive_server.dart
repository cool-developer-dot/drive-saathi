import 'dart:convert';
import 'dart:io';

import 'package:drive_saathi/platform/drive_platform.dart';

/// Answers like Google Drive for the few calls the app makes, on this
/// computer, so that the real code runs over real HTTP.
class FakeDriveServer {
  FakeDriveServer._(this._server) {
    _server.listen(_answer);
  }

  static Future<FakeDriveServer> start() async =>
      FakeDriveServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;

  /// Id to contents, oldest first.
  final files = <String, List<int>>{};
  final requests = <String>[];

  /// The only key that works.
  String key = 'key-1';

  /// Answer the next call with this status and text.
  (int, String)? failNext;

  /// Where the upload's second step is sent; null for this server.
  String? uploadAddress;
  bool revoked = false;
  int _next = 0;

  Uri get address => Uri.parse('http://127.0.0.1:${_server.port}');

  Future<void> stop() => _server.close(force: true);

  static DateTime madeAt(int number) => DateTime.utc(2026, 12, number + 1, 9);

  Future<void> _answer(HttpRequest request) async {
    final answer = request.response;
    final path = request.uri.path;
    requests.add('${request.method} $path');
    void json(Object value) => answer
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(value));

    if (failNext case (final status, final text)?) {
      failNext = null;
      answer
        ..statusCode = status
        ..write(text);
    } else if (path == '/revoke') {
      revoked = await utf8.decodeStream(request) == 'token=$key';
    } else if (request.headers.value('authorization') != 'Bearer $key') {
      answer.statusCode = HttpStatus.unauthorized;
    } else if (path == '/drive/v3/about') {
      json({
        'user': {'emailAddress': 'driver@example.com'},
      });
    } else if (path == '/upload/drive/v3/files') {
      final about = jsonDecode(await utf8.decodeStream(request)) as Map;
      if ((about['parents'] as List).single != 'appDataFolder') {
        answer.statusCode = HttpStatus.badRequest;
      }
      answer.headers.set('location', uploadAddress ?? '$address/put');
    } else if (path == '/put') {
      final bytes = [for (final part in await request.toList()) ...part];
      if (bytes.length != request.contentLength) {
        answer.statusCode = HttpStatus.badRequest;
      }
      files['f${_next++}'] = bytes;
      json({'id': 'f${_next - 1}'});
    } else if (path == '/drive/v3/files') {
      if (request.uri.queryParameters['spaces'] != 'appDataFolder') {
        answer.statusCode = HttpStatus.forbidden;
      }
      json({
        'files': [
          for (final id in files.keys.toList().reversed)
            {
              'id': id,
              'createdTime': madeAt(int.parse(id.substring(1)))
                  .toIso8601String(),
            },
        ],
      });
    } else {
      final id = path.split('/').last;
      final bytes = files[id];
      if (bytes == null) {
        answer.statusCode = HttpStatus.notFound;
      } else if (request.method == 'DELETE') {
        files.remove(id);
        answer.statusCode = HttpStatus.noContent;
      } else {
        answer.add(bytes);
      }
    }
    await answer.close();
  }
}

/// Google's permission, without Google.
class FakeDriveKeys implements DriveKeys {
  FakeDriveKeys({this.key});

  String? key;

  /// What the driver's "Allow" gives; null when they close the screen.
  String? granted = 'key-1';
  final forgotten = <String>[];

  @override
  Future<String?> quiet() async => key;

  @override
  Future<String?> ask() async => key = granted;

  @override
  Future<void> forget(String old) async {
    forgotten.add(old);
    // Google hands out a new one on the next question.
    if (key == old) key = granted;
  }
}
