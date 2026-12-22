import 'dart:convert';
import 'dart:io';

import 'text_rules.dart';

/// Fails when a text is missing or unfinished in English, Urdu or Arabic, or
/// is written straight into the code. Run it from the project folder:
///
///     dart run tool/check_text.dart
void main() {
  final problems = checkProject();
  if (problems.isEmpty) {
    stdout.writeln('Text check passed.');
    return;
  }
  problems.forEach(stderr.writeln);
  stderr.writeln('Text check: ${problems.length} to fix.');
  exitCode = 1;
}

Map<String, Map<String, dynamic>> readTranslations() => {
  for (final language in ['en', 'ur', 'ar'])
    language: jsonDecode(
      File('lib/l10n/app_$language.arb').readAsStringSync(),
    ) as Map<String, dynamic>,
};

/// The app's own Dart files, without generated ones.
List<File> dartFiles() => [
  for (final file in Directory('lib').listSync(recursive: true))
    if (file is File &&
        file.path.endsWith('.dart') &&
        !file.path.startsWith('lib/l10n/gen/') &&
        !file.path.endsWith('.g.dart') &&
        !file.path.endsWith('.steps.dart'))
      file,
]..sort((a, b) => a.path.compareTo(b.path));

List<String> checkProject() => [
  ...checkTranslations(readTranslations()),
  for (final file in dartFiles())
    ...checkCode(file.path, file.readAsStringSync()),
  for (final file in Directory('android/app').listSync(recursive: true))
    if (file is File && !file.path.contains('/build/')) ...[
      if (file.path.endsWith('.kt'))
        ...checkCode(file.path, file.readAsStringSync()),
      if (file.path.endsWith('.xml') || file.path.endsWith('.kts'))
        ...checkAndroid(file.path, file.readAsStringSync()),
    ],
];
