import 'dart:async';

import '../../domain/feedback.dart';

/// Where feedback goes. The form knows only this.
abstract interface class FeedbackSender {
  /// True while nothing really leaves the phone; the form then says so.
  bool get isTest;

  /// Throws [FeedbackNotSent] when it did not arrive.
  Future<void> send(FeedbackEntry entry);
}

enum FeedbackFailure {
  noInternet,
  tooSlow,
  refused,

  /// Refused after a try whose answer was lost. The server takes each message
  /// once, so either it is there already or it is not wanted.
  maybeSent,
}

class FeedbackNotSent implements Exception {
  const FeedbackNotSent(this.why);

  final FeedbackFailure why;
}

/// Online storage that can only be added to.
abstract interface class FeedbackStore {
  /// Finishes only when the server has the message. Must never keep it on the
  /// phone to send it later. Throws [FeedbackNotSent].
  Future<void> create(String id, Map<String, Object> fields);

  /// Drops the connection, with anything still on its way.
  Future<void> close();
}

/// Sends now or not at all: the message does not leave later, and trying again
/// cannot send it twice.
class OnlineFeedbackSender implements FeedbackSender {
  OnlineFeedbackSender(this._store, {this.limit = const Duration(seconds: 20)});

  final FeedbackStore _store;
  final Duration limit;

  /// Messages whose answer was lost on the way, so they may have arrived.
  final _unsure = <String>{};

  @override
  bool get isTest => false;

  @override
  Future<void> send(FeedbackEntry entry) async {
    try {
      await _store.create(entry.id, entry.toFields()).timeout(limit);
    } on TimeoutException {
      _unsure.add(entry.id);
      throw const FeedbackNotSent(FeedbackFailure.tooSlow);
    } on FeedbackNotSent catch (error) {
      if (error.why == FeedbackFailure.refused) {
        if (!_unsure.contains(entry.id)) rethrow;
        throw const FeedbackNotSent(FeedbackFailure.maybeSent);
      }
      _unsure.add(entry.id);
      rethrow;
    } finally {
      try {
        await _store.close().timeout(const Duration(seconds: 2));
      } on Object {
        // Already closed, or never opened.
      }
    }
  }
}

/// Keeps feedback in memory. No network and no files.
class TestFeedbackSender implements FeedbackSender {
  TestFeedbackSender({this.isTest = true});

  final sent = <FeedbackEntry>[];

  /// Makes the next [send] fail in this way.
  FeedbackFailure? failNext;

  @override
  final bool isTest;

  @override
  Future<void> send(FeedbackEntry entry) async {
    if (failNext case final why?) {
      failNext = null;
      throw FeedbackNotSent(why);
    }
    sent.add(entry);
  }
}
