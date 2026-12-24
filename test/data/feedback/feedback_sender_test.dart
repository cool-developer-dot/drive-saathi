import 'dart:async';

import 'package:drive_saathi/data/feedback/feedback_sender.dart';
import 'package:drive_saathi/domain/feedback.dart';
import 'package:flutter_test/flutter_test.dart';

/// A server that keeps what it gets and takes each number once.
class _Server implements FeedbackStore {
  final messages = <String, Map<String, Object>>{};
  FeedbackFailure? fail;

  /// The message arrives, but the answer never does.
  bool silent = false;

  /// The connection hangs before the message leaves.
  bool stuck = false;
  int closed = 0;

  @override
  Future<void> create(String id, Map<String, Object> fields) async {
    if (stuck) return Completer<void>().future;
    if (fail case final why?) throw FeedbackNotSent(why);
    if (messages.containsKey(id)) {
      throw const FeedbackNotSent(FeedbackFailure.refused);
    }
    messages[id] = fields;
    if (silent) return Completer<void>().future;
  }

  @override
  Future<void> close() async => closed++;
}

void main() {
  late _Server server;
  late OnlineFeedbackSender sender;

  setUp(() {
    server = _Server();
    sender = OnlineFeedbackSender(
      server,
      limit: const Duration(milliseconds: 20),
    );
  });

  FeedbackEntry entry({String id = 'a', String? contact}) => FeedbackEntry(
    id: id,
    type: FeedbackType.problem,
    message: ' Hello ',
    contact: contact,
    appVersion: '0.9.0+3',
    language: 'ur',
  );
  Matcher fails(FeedbackFailure why) =>
      throwsA(isA<FeedbackNotSent>().having((e) => e.why, 'why', why));

  test('sent: exactly the fields the rules allow', () async {
    await sender.send(entry(contact: '0300'));
    await sender.send(entry(id: 'b', contact: ' '));
    expect(server.messages, {
      'a': {
        'type': 'problem',
        'message': 'Hello',
        'contact': '0300',
        'appVersion': '0.9.0+3',
        'language': 'ur',
      },
      'b': {
        'type': 'problem',
        'message': 'Hello',
        'appVersion': '0.9.0+3',
        'language': 'ur',
      },
    });
    expect(sender.isTest, isFalse);
  });

  test('refused and no internet are told apart', () async {
    for (final why in [FeedbackFailure.refused, FeedbackFailure.noInternet]) {
      server.fail = why;
      await expectLater(sender.send(entry()), fails(why));
    }
    expect(server.messages, isEmpty);
  });

  test('too slow: stops, and drops the connection', () async {
    server.stuck = true;
    await expectLater(sender.send(entry()), fails(FeedbackFailure.tooSlow));
    expect(server.closed, 1);
  });

  test('the connection is closed after every try', () async {
    await sender.send(entry());
    server.fail = FeedbackFailure.noInternet;
    await expectLater(sender.send(entry()), throwsA(anything));
    expect(server.closed, 2);
  });

  test('a lost answer: it arrives once, and we say we are not sure', () async {
    server.silent = true;
    await expectLater(sender.send(entry()), fails(FeedbackFailure.tooSlow));
    server.silent = false;
    for (var i = 0; i < 2; i++) {
      await expectLater(sender.send(entry()), fails(FeedbackFailure.maybeSent));
    }
    expect(server.messages, hasLength(1));
  });

  test('no internet first, then sent', () async {
    server.fail = FeedbackFailure.noInternet;
    await expectLater(sender.send(entry()), fails(FeedbackFailure.noInternet));
    server.fail = null;
    await sender.send(entry());
    expect(server.messages, hasLength(1));
  });

  test('a message that was simply refused is called not sent', () async {
    server.fail = FeedbackFailure.refused;
    for (var i = 0; i < 3; i++) {
      await expectLater(sender.send(entry()), fails(FeedbackFailure.refused));
    }
  });
}
