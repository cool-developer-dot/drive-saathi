/// What a driver writes to us about.
enum FeedbackType { idea, problem, partner }

/// One message, holding everything that is sent and nothing else.
class FeedbackEntry {
  FeedbackEntry({
    required this.type,
    required String message,
    String? contact,
    required this.appVersion,
    required this.language,
  }) : message = message.trim(),
       contact = _blankToNull(contact) {
    if (this.message.isEmpty || this.message.length > maxMessage) {
      throw ArgumentError.value(message.length, 'message length');
    }
    if ((this.contact?.length ?? 0) > maxContact) {
      throw ArgumentError.value(contact!.length, 'contact length');
    }
  }

  static const maxMessage = 1000;
  static const maxContact = 100;

  final FeedbackType type;
  final String message;

  /// How to reply, if the driver wants a reply.
  final String? contact;
  final String appVersion;
  final String language;

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
