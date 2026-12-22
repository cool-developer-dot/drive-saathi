/// What a driver writes to us about.
enum FeedbackType { idea, problem, partner }

/// One message, holding everything that is sent and nothing else.
class FeedbackEntry {
  FeedbackEntry({
    required this.id,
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

  /// A random number for this message. Sending the same message again keeps
  /// it, so the message can never arrive twice.
  final String id;
  final FeedbackType type;
  final String message;

  /// How to reply, if the driver wants a reply.
  final String? contact;
  final String appVersion;
  final String language;

  bool saysTheSameAs(FeedbackEntry other) =>
      type == other.type &&
      message == other.message &&
      contact == other.contact &&
      appVersion == other.appVersion &&
      language == other.language;

  /// The fields as they are stored. `firebase/firestore.rules` allows exactly
  /// these, plus the time, which the server adds.
  Map<String, Object> toFields() => {
    'type': type.name,
    'message': message,
    'contact': ?contact,
    'appVersion': appVersion,
    'language': language,
  };

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
