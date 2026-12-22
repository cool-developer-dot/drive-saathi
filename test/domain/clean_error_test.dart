import 'package:drive_saathi/domain/clean_error.dart';
import 'package:drive_saathi/domain/feedback.dart';
import 'package:flutter_test/flutter_test.dart';

FeedbackEntry _entry(String message) => FeedbackEntry(
  id: '',
  type: FeedbackType.idea,
  message: message,
  appVersion: '',
  language: 'en',
);

void main() {
  test('says the kind of error, never its wording', () {
    final clean = CleanError.of(
      const FormatException('LEA-1234 has no number', 'My Corolla, Rs 8040'),
      null,
    );
    expect('$clean', 'FormatException');
    expect('${clean.stack}', isEmpty);
  });

  test('keeps the database code and the names of Flutter parts', () {
    expect(
      CleanError.of(StateError('x'), null, code: 1299).kind,
      contains('code 1299'),
    );
    expect(
      CleanError.of(StateError('x'), null, library: 'widgets library').kind,
      'StateError in widgets library',
    );
    expect(
      CleanError.of(StateError('x'), null, library: 'Ali 0300 1234567').kind,
      'StateError',
    );
  });

  test('a real stack trace is kept, step by step', () {
    late StackTrace real;
    try {
      [''].map(_entry).toList();
    } on ArgumentError catch (_, stack) {
      real = stack;
    }
    final steps = '${CleanError.of(StateError(''), real).stack}'.split('\n');
    expect(steps.first, contains('new FeedbackEntry (package:drive_saathi/'));
    // On a phone every step is in a package. Only here, the steps inside this
    // test are files on the computer, and those are dropped.
    expect(steps, [
      for (final line in '$real'.trim().split('\n'))
        if (line.startsWith('#') && !line.contains('(file:')) line,
    ]);
  });

  test('anything else inside a stack trace is dropped', () {
    final clean = CleanError.of(
      StateError(''),
      StackTrace.fromString('''
SqliteException(1299): NOT NULL, parameters: LEA-1234, Rs 8040
#0      FuelLogRepository.add (package:drive_saathi/data/fuel.dart:12:5)
note: paid by Ali
#1      LEA-1234 (note of the driver)
<asynchronous suspension>
#2      _rootRun (dart:async/zone.dart:1399:13)
#3      _State.<fn>.<fn> (package:a/b_c-d.dart)
'''),
    );
    expect('${clean.stack}'.split('\n'), [
      '#0      FuelLogRepository.add (package:drive_saathi/data/fuel.dart:12:5)',
      '#2      _rootRun (dart:async/zone.dart:1399:13)',
      '#3      _State.<fn>.<fn> (package:a/b_c-d.dart)',
    ]);
  });
}
