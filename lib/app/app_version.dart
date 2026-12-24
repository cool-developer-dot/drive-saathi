/// The version in pubspec.yaml, written into every backup file.
/// A test keeps the two the same.
const appVersion = '0.9.0+3';

/// As people see it: "0.9.0 (1)".
final shownVersion = '${appVersion.replaceFirst('+', ' (')})';
