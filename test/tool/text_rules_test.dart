import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_text.dart';
import '../../tool/export_text.dart';
import '../../tool/text_rules.dart';

/// The text check itself: it passes on the project, and catches each kind of
/// mistake it is there for.
void main() {
  test('the project passes', () => expect(checkProject(), isEmpty));

  group('translations', () {
    List<String> check(String? en, String? ur, String? ar) =>
        checkTranslations({
          'en': {'x': ?en},
          'ur': {'x': ?ur},
          'ar': {'x': ?ar},
        }, allowedSame: const {});
    const arabicDays =
        '{n, plural, =1{يوم} =2{يومان} few{{n} أيام} many{{n} يومًا} '
        'other{{n} يوم}}';

    test('complete texts pass', () {
      expect(check('Hi {name}', 'سلام {name}', 'مرحبا {name}'), isEmpty);
      expect(
        check(
          '{n, plural, =1{day} other{{n} days}}',
          '{n, plural, other{{n} دن}}',
          arabicDays,
        ),
        isEmpty,
      );
    });

    test('missing in one language, also when that is English', () {
      expect(check('Hi', 'سلام', null).single, contains('missing in ar'));
      expect(check('Hi', ' ', 'مرحبا').single, contains('missing in ur'));
      expect(check(null, 'سلام', 'مرحبا').single, contains('missing in en'));
    });

    test('a placeholder that is lost, renamed or extra', () {
      expect(check('Hi {name}', 'سلام', 'مرحبا {name}').single, contains('ur'));
      expect(
        check('Hi {name}', 'سلام {name}', 'مرحبا {nam}').single,
        contains('ar uses {nam}'),
      );
      expect(check('Hi', 'سلام {name}', 'مرحبا').single, contains('ur uses'));
    });

    test('a plural that is lost, short of a case, or broken', () {
      const en = '{n, plural, =1{day} other{{n} days}}';
      const ur = '{n, plural, other{{n} دن}}';
      expect(check(en, '{n} دن', arabicDays).single, contains('counted'));
      expect(
        check(en, ur, '{n, plural, =1{يوم} other{{n} يوم}}').single,
        contains('"two", "few", "many"'),
      );
      expect(
        check(en, ur, arabicDays.substring(0, arabicDays.length - 1)).single,
        contains('never closed'),
      );
    });

    test('left in English, unless allowed', () {
      expect(
        check('Save', 'Save', 'حفظ').single,
        contains('still the English'),
      );
      const allowed = {'x': 'a reason'};
      expect(
        checkTranslations({
          'en': {'x': '%'},
          'ur': {'x': '%'},
          'ar': {'x': '%'},
        }, allowedSame: allowed),
        isEmpty,
      );
      // An allowance nobody needs any more is reported too.
      expect(
        checkTranslations({
          'en': {'x': 'Save'},
          'ur': {'x': 'محفوظ'},
          'ar': {'x': 'حفظ'},
        }, allowedSame: allowed).single,
        contains('allow-list'),
      );
    });

    test('the allow-list stays short and every entry has a reason', () {
      expect(sameInEveryLanguage, hasLength(4));
      for (final reasons in [
        sameInEveryLanguage,
        filesWithoutUserText,
        textAllowedInCode,
      ]) {
        expect(reasons.values, everyElement(isNotEmpty));
      }
    });
  });

  group('text in code', () {
    for (final code in [
      "Text('Save')",
      "Text('save')",
      'const Text(\n  "Save changes",\n)',
      "Text('\$count vehicles')",
      "Text('\${f.number(n)} km')",
      "IconButton(tooltip: 'delete')",
      "Semantics(label: 'back')",
      "InputDecoration(labelText: 'Note')",
      "final s = 'Your backup is ready';",
      "final s = 'محفوظ کریں';",
      "final s = ok ? l.done : 'Not done yet';",
      "l.greet('\${x ? 'Good morning' : name}')",
      "TextSpan(text: 'hello')",
      'Toast.makeText(this, \'No file app found\', 1)',
    ]) {
      test(
        'catches $code',
        () => expect(checkCode('a.dart', code), hasLength(1)),
      );
    }

    for (final code in [
      'Text(l.actionSave)',
      "import 'package:a/b.dart';",
      "// Text('Save changes')",
      "/* Text('Save changes') */",
      "debugPrint('Backup failed: \$error');",
      "throw StateError('No such row');",
      "db.customSelect('SELECT a FROM b '\n 'WHERE c IS NULL')",
      "RegExp('one two')",
      "Text('\\u2068\$name\\u2069')",
      "Text('\$a · \$b')",
      "context.push('/add-fuel')",
      "const key = 'last_backup_at';",
      "Text('')",
    ]) {
      test('allows $code', () => expect(checkCode('a.dart', code), isEmpty));
    }
  });

  test('text in Android files', () {
    expect(
      checkAndroid('m.xml', '<activity android:label="My app" />'),
      hasLength(1),
    );
    expect(
      checkAndroid('s.xml', '<string name="x">Hello there</string>'),
      hasLength(1),
    );
    expect(
      checkAndroid('b.kts', 'resValue("string", "x", "Hello")'),
      hasLength(1),
    );
    expect(
      checkAndroid('m.xml', '<a android:label="@string/app_name" />'),
      isEmpty,
    );
  });

  test('the reviewer spreadsheet says where every text appears', () {
    final rows = textRows();
    final english = readTranslations()['en']!.keys.where(
      (k) => !k.startsWith('@'),
    );
    expect(rows.skip(1).map((r) => r.first), english);
    for (final row in rows) {
      expect(row, hasLength(5));
      expect(row, everyElement(isNotEmpty), reason: row.first);
    }
    expect(spreadsheet(rows).take(2), 'PK'.codeUnits);
  });
}
