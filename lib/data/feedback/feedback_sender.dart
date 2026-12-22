import '../../domain/feedback.dart';

/// Where feedback goes. The form knows only this, so a real sender can be
/// added later without changing it.
abstract interface class FeedbackSender {
  /// True while nothing really leaves the phone; the form then says so.
  bool get isTest;

  /// Throws when it could not be sent.
  Future<void> send(FeedbackEntry entry);
}

/// Keeps feedback in memory. No network and no files.
class TestFeedbackSender implements FeedbackSender {
  final sent = <FeedbackEntry>[];

  /// Makes the next [send] fail.
  bool failNext = false;

  @override
  bool get isTest => true;

  @override
  Future<void> send(FeedbackEntry entry) async {
    if (failNext) {
      failNext = false;
      throw StateError('asked to fail');
    }
    sent.add(entry);
  }
}
