/// The rules behind `dart run tool/check_text.dart`. No packages needed, so
/// it can run before anything else in CI.
library;

/// Texts that are the same in every language on purpose: key to reason.
const sameInEveryLanguage = {
  'appTitle': 'The brand name',
  'unitKwhShort': 'International symbol for kilowatt-hour',
  'reportPercent': 'Only a number and the percent sign',
  'valueUnknown': 'A dash that stands for "no value"',
};

/// Files whose text no driver ever sees: path to reason.
const filesWithoutUserText = {
  'lib/features/gallery/component_gallery_screen.dart':
      'Component gallery, dev builds only',
  'lib/domain/clean_error.dart': 'Crash reports, read only by us',
};

/// Text allowed in code: the exact text to the reason.
const textAllowedInCode = {
  'English': 'Language names are shown in their own script',
  'اردو': 'Language names are shown in their own script',
  'العربية': 'Language names are shown in their own script',
  'km/L': 'Unit symbol',
  'L/100 km': 'Unit symbol',
  'MPG (US)': 'Unit symbol',
  'MPG (UK)': 'Unit symbol',
  'Rs': 'Currency symbol',
  'Inter': 'Name of a font file',
  'Noto Naskh Arabic': 'Name of a font, on the licence page',
  'Noto Nastaliq Urdu': 'Name of a font, on the licence page',
  'kg': 'Unit symbol',
  'kWh': 'Unit symbol',
  'mi/\$': 'Unit symbol',
  'km/\$': 'Unit symbol',
  '\$/100 km': 'Unit symbol',
  'DriveSaathi': 'The brand name',
  'Rs 999': 'The price in the dev app, where nothing is sold',
  r'(SELECT COUNT(*) FROM $ ': 'A database question',
  'WHERE julianday(updated_at) > julianday(?1))': 'A database question',
  'createdTime desc': 'Google Drive: newest first',
  r'Bearer $': 'Google Drive: the key of a request',
  r'status $': 'For the log only',
  'DriveSaathi Dev': 'The brand name of the test app',
};

const _pluralCases = {
  'en': {'other'},
  'ur': {'other'},
  // 1, 2, 3 to 10, 11 to 99, and 100 all read differently in Arabic.
  'ar': {'one', 'two', 'few', 'many', 'other'},
};

/// Problems in the translations. [languages] maps "en", "ur" and "ar" to
/// their decoded ARB files; English is the template.
List<String> checkTranslations(
  Map<String, Map<String, dynamic>> languages, {
  Map<String, String> allowedSame = sameInEveryLanguage,
}) {
  final problems = <String>[];
  final keys = {
    for (final arb in languages.values)
      ...arb.keys.where((k) => !k.startsWith('@')),
  };
  for (final key in keys) {
    final present = <String, String>{};
    for (final MapEntry(key: language, value: arb) in languages.entries) {
      final text = arb[key];
      if (text is! String || text.trim().isEmpty) {
        problems.add('$key: missing in $language');
      } else {
        present[language] = text;
      }
    }
    final english = present['en'];
    if (english == null) continue;
    final wanted = MessageShape.of(english);
    for (final MapEntry(key: language, value: text) in present.entries) {
      final MessageShape shape;
      try {
        shape = MessageShape.of(text);
      } on FormatException catch (error) {
        problems.add('$key: $language ${error.message}');
        continue;
      }
      if (!_same(shape.placeholders, wanted.placeholders)) {
        problems.add(
          '$key: $language uses {${shape.placeholders.join('}, {')}}, '
          'English uses {${wanted.placeholders.join('}, {')}}',
        );
      }
      if (!_same(shape.plurals.keys.toSet(), wanted.plurals.keys.toSet())) {
        problems.add('$key: $language and English differ in what is counted');
      }
      for (final MapEntry(key: name, value: cases) in shape.plurals.entries) {
        final missing = (_pluralCases[language] ?? {'other'}).difference({
          for (final c in cases) _exact[c] ?? c,
        });
        if (missing.isNotEmpty) {
          problems.add(
            '$key: $language has no text for "${missing.join('", "')}" '
            'of {$name}',
          );
        }
      }
      if (language != 'en' &&
          text == english &&
          !allowedSame.containsKey(key)) {
        problems.add('$key: $language is still the English text');
      }
    }
  }
  for (final key in allowedSame.keys) {
    final same = languages.values.map((arb) => arb[key]).toSet();
    if (!keys.contains(key) || same.length == languages.length) {
      problems.add('$key: no longer needs to be on the allow-list');
    }
  }
  return problems;
}

const _exact = {'=0': 'zero', '=1': 'one', '=2': 'two'};

bool _same(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

/// What a message needs from the code: its placeholders, and the cases of
/// each plural.
class MessageShape {
  MessageShape._(this.placeholders, this.plurals);

  factory MessageShape.of(String message) {
    final shape = MessageShape._({}, {});
    shape._read(message);
    return shape;
  }

  final Set<String> placeholders;
  final Map<String, Set<String>> plurals;

  static final _plural = RegExp(r'^\s*(\w+)\s*,\s*(plural|select)\s*,');
  static final _case = RegExp(r'\s*(=\d+|\w+)\s*\{');

  void _read(String text) {
    var i = 0;
    while (i < text.length) {
      if (text[i] == '}') throw const FormatException('has a stray }');
      if (text[i] != '{') {
        i++;
        continue;
      }
      final end = _closing(text, i);
      final inside = text.substring(i + 1, end);
      if (_plural.firstMatch(inside) case final match?) {
        final name = match[1]!;
        placeholders.add(name);
        final cases = plurals.putIfAbsent(name, () => {});
        var at = match.end;
        while (at < inside.length && inside.substring(at).trim().isNotEmpty) {
          final next = _case.matchAsPrefix(inside, at);
          if (next == null) throw const FormatException('has a broken plural');
          cases.add(next[1]!);
          final close = _closing(inside, next.end - 1);
          _read(inside.substring(next.end, close));
          at = close + 1;
        }
      } else {
        placeholders.add(inside.trim());
      }
      i = end + 1;
    }
  }

  static int _closing(String text, int open) {
    var depth = 0;
    for (var i = open; i < text.length; i++) {
      if (text[i] == '{') depth++;
      if (text[i] == '}' && --depth == 0) return i;
    }
    throw const FormatException('has a { that is never closed');
  }
}

/// A text in quotes, with "$" where the code fills something in.
typedef Literal = ({String text, int line, String before});

/// Every quoted text in Dart or Kotlin code, leaving out comments.
List<Literal> readLiterals(String source) {
  final found = <Literal>[];
  _scan(source, 0, found, until: null);
  return found;
}

int _scan(String s, int start, List<Literal> found, {required String? until}) {
  var i = start;
  var depth = 0;
  while (i < s.length) {
    final c = s[i];
    if (s.startsWith('//', i)) {
      final end = s.indexOf('\n', i);
      i = end < 0 ? s.length : end;
    } else if (s.startsWith('/*', i)) {
      final end = s.indexOf('*/', i + 2);
      i = end < 0 ? s.length : end + 2;
    } else if (c == '"' || c == "'") {
      final raw =
          i > 0 && s[i - 1] == 'r' && (i < 2 || !_word.hasMatch(s[i - 2]));
      i = _literal(s, i, raw, found);
    } else if (until != null && c == '{') {
      depth++;
      i++;
    } else if (until != null && c == until) {
      if (depth == 0) return i + 1;
      depth--;
      i++;
    } else {
      i++;
    }
  }
  return i;
}

int _literal(String s, int start, bool raw, List<Literal> found) {
  final quote = s.startsWith(s[start] * 3, start) ? s[start] * 3 : s[start];
  final text = StringBuffer();
  final slot = found.length;
  var i = start + quote.length;
  while (i < s.length && !s.startsWith(quote, i)) {
    if (!raw && s[i] == r'\') {
      // Escapes such as \u2068 are layout marks, not words.
      final unicode = RegExp(r'\\u(\{[^}]*\}|[0-9A-Fa-f]{4})')
          .matchAsPrefix(s, i);
      i = unicode?.end ?? i + 2;
    } else if (!raw && s.startsWith(r'${', i)) {
      text.write(r'$');
      i = _scan(s, i + 2, found, until: '}');
    } else if (!raw && s[i] == r'$' && i + 1 < s.length) {
      text.write(r'$');
      i++;
      while (i < s.length && _word.hasMatch(s[i])) {
        i++;
      }
    } else {
      text.write(s[i]);
      i++;
    }
  }
  final lineStart = s.lastIndexOf('\n', start) + 1;
  // The last bit of code before the text, across line breaks.
  final before = s
      .substring(start < 200 ? 0 : start - 200, start)
      .replaceAll(RegExp(r'\s+'), ' ');
  found.insert(slot, (
    text: text.toString(),
    line: '\n'.allMatches(s.substring(0, lineStart)).length + 1,
    before: before,
  ));
  return i + quote.length;
}

final _word = RegExp(r'\w');
final _letters = RegExp(r'\p{L}{2,}', unicode: true);
final _latinOnly = RegExp(r'^[\x00-\x7F]*$');

/// Where a widget or a notification takes text to show.
final _shown = RegExp(
  r'(\b(Text|Text\.rich|setTitle|setContentTitle|setContentText|setMessage|'
  r'setText|AlertMessage)\(|'
  r'\b(text|label|labelText|hintText|helperText|errorText|counterText|'
  r'prefixText|suffixText|title|subtitle|body|message|tooltip|hint|value|'
  r'semanticLabel|semanticsLabel|dueText|actionLabel|undoLabel|channelName|'
  r'channelDescription|barrierLabel):) *(const )?$',
);

/// Text for developers or for machines, never on screen.
final _notShown = RegExp(
  r'(\b(debugPrint|print|assert|RegExp|customStatement|customSelect|'
  r'customUpdate|customInsert|\w*Exception|\w*Error(\.\w+)?|DataClassName|'
  r'Suppress|Deprecated|require|check|error|damaged)\([^()]*|\bLog\.\w\([^()]*|'
  r'\b(import|export|part|part of|library) |\breason: |'
  r'\bfontFamily: )$',
);

/// SQL, and what an object prints about itself while debugging.
final _machine = RegExp(
  r'^(SELECT|INSERT|UPDATE|DELETE|CREATE|DROP|PRAGMA|VACUUM|ATTACH|DETACH|'
  r'WHERE|SQLite format) |^\w+\(\$',
);

/// Text that reads like words for a person: another script, or two words
/// with a space, or one word starting with a capital.
bool _readsAsText(String text) {
  if (!_letters.hasMatch(text.replaceAll(r'$', ' '))) return false;
  if (!_latinOnly.hasMatch(text)) return true;
  return RegExp(r"^[^\w$]*[A-Z][a-z]+([ ,.:!?'’…]|$)").hasMatch(text) ||
      RegExp(r'([A-Za-z]{2,}|\$)[,.:]? +([A-Za-z]{2,}|\$)').hasMatch(text);
}

final _afterQuote = RegExp('[\'"] \$');

/// Text written straight into the code of [path] instead of the ARB files.
List<String> checkCode(String path, String source) {
  if (filesWithoutUserText.containsKey(path)) return const [];
  final problems = <String>[];
  var machine = false;
  for (final (:text, :line, :before) in readLiterals(source)) {
    // Quoted parts that follow each other make one text.
    final continues = machine && _afterQuote.hasMatch(before);
    machine =
        continues || _notShown.hasMatch(before) || _machine.hasMatch(text);
    if (machine || textAllowedInCode.containsKey(text)) continue;
    final hasWords = _letters.hasMatch(text.replaceAll(r'$', ' '));
    if (_readsAsText(text) || (hasWords && _shown.hasMatch(before))) {
      problems.add('$path:$line: "$text" is written in the code');
    }
  }
  return problems;
}

/// Text in the Android manifest, resources and Gradle files.
List<String> checkAndroid(String path, String source) {
  final problems = <String>[];
  final patterns = [
    // android:label="Some text" instead of a @string.
    RegExp(r'android:(?:label|description|title|text|hint)="([^@"][^"]*)"'),
    RegExp(r'<string [^>]*>([^<]*)</string>'),
    RegExp(r'resValue\(\s*"string",\s*"[^"]*",\s*"([^"]*)"'),
  ];
  for (final pattern in patterns) {
    for (final match in pattern.allMatches(source)) {
      if (textAllowedInCode.containsKey(match[1])) continue;
      final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
      problems.add('$path:$line: "${match[1]}" is written in the code');
    }
  }
  return problems;
}
