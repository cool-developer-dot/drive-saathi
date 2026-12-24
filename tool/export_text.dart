import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import 'check_text.dart';
import 'text_rules.dart';

/// Writes every text of the app to one spreadsheet for native reviewers:
/// key, English, Urdu, Arabic, and where it appears.
///
///     dart run tool/export_text.dart build/DriveSaathi-texts.xlsx
void main(List<String> arguments) {
  final path = arguments.firstOrNull ?? 'build/DriveSaathi-texts.xlsx';
  final rows = textRows();
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(spreadsheet(rows));
  stdout.writeln('${rows.length - 1} texts written to $path');
  final unused = [
    for (final row in rows)
      if (row.last.isEmpty) row.first,
  ];
  if (unused.isNotEmpty) stdout.writeln('Used nowhere: ${unused.join(', ')}');
}

/// A header, then one row for each text.
List<List<String>> textRows() {
  final arb = readTranslations();
  final places = _places(arb['en']!.keys.where((k) => !k.startsWith('@')));
  return [
    ['Key', 'English', 'Urdu', 'Arabic', 'Where it appears'],
    for (final MapEntry(:key, value: where) in places.entries)
      [
        key,
        for (final language in ['en', 'ur', 'ar'])
          arb[language]![key] as String,
        [
          where.join(', '),
          if (sameInEveryLanguage[key] case final reason?)
            'the same in every language on purpose: ${reason.toLowerCase()}',
        ].join('; '),
      ],
  ];
}

/// What a reviewer would call each part of the app.
const _names = {
  'lib/app/': 'Whole app',
  'lib/core/widgets/glass_bottom_nav.dart': 'Bottom bar',
  'lib/core/widgets/numeric_keypad.dart': 'Number keypad',
  'lib/core/widgets/keypad_field.dart': 'Number keypad',
  'lib/core/widgets/vehicle_fields.dart': 'Vehicle form',
  'lib/core/widgets/spending_': 'Charts',
  'lib/core/widgets/trend_line_chart.dart': 'Charts',
  'lib/core/': 'Several screens',
  'lib/data/alerts/': 'Alerts (notifications)',
  'lib/background/': 'Alerts (notifications)',
  'lib/features/about/': 'About',
  'lib/features/ads/ad_banner.dart': 'Label above an ad',
  'lib/features/ads/': 'Add a vehicle past the free limit',
  'lib/features/backup/': 'Backup and restore',
  'lib/features/dashboard/': 'Home',
  'lib/features/feedback/': 'Send feedback (test app only)',
  'lib/features/fuel/': 'Add fuel',
  'lib/features/gallery/': 'Component gallery (test app only)',
  'lib/features/history/': 'History',
  'lib/features/logs/expense_screen.dart': 'Add expense',
  'lib/features/logs/service_screen.dart': 'Add service',
  'lib/features/logs/odometer_screen.dart': 'Odometer reading',
  'lib/features/logs/': 'Forms for logs',
  'lib/features/onboarding/': 'First steps (onboarding)',
  'lib/features/pro/': 'DriveSaathi Pro',
  'lib/features/reminders/reminder_form_screen.dart': 'Reminder form',
  'lib/features/reminders/': 'Reminders',
  'lib/features/reports/': 'Reports',
  'lib/features/settings/': 'Settings',
  'lib/features/shell/': 'Bottom bar and + menu',
  'lib/features/vehicles/vehicle_form_screen.dart': 'Vehicle form',
  'lib/features/vehicles/': 'Vehicles',
};

/// Null for code that shows nothing itself.
String? _place(String path) =>
    _names.entries.where((e) => path.startsWith(e.key)).firstOrNull?.value;

/// The places that use each text, also through a helper such as
/// `l.fuel(type)`.
Map<String, Set<String>> _places(Iterable<String> keys) {
  final sources = {
    for (final file in dartFiles()) file.path: file.readAsStringSync(),
  };
  // Helper methods on the texts, and which texts each one returns.
  final helpers = <String, String>{};
  final outside = <String, String>{};
  for (final MapEntry(key: path, value: source) in sources.entries) {
    var rest = source;
    for (final block in RegExp(
      r'^extension \w+ on AppLocalizations \{\n(.*?)^\}',
      multiLine: true,
      dotAll: true,
    ).allMatches(source)) {
      rest = rest.replaceFirst(block[0]!, '');
      for (final method in RegExp(
        r'^  \w+\??(?:<\w+>)? (?:get )?(\w+)\b.*?(?=^  \w+\??(?:<\w+>)? '
        r'(?:get )?\w+(?:\(| =>)|(?![\s\S]))',
        multiLine: true,
        dotAll: true,
      ).allMatches(block[1]!)) {
        helpers.update(
          method[1]!,
          (body) => body + method[0]!,
          ifAbsent: () => method[0]!,
        );
      }
    }
    outside[path] = rest;
  }

  Set<String> find(String name, Set<String> seen) {
    if (!seen.add(name)) return {};
    // A helper is called with something in brackets.
    final end = helpers.containsKey(name) ? r'\(' : r'\b';
    final used = RegExp('\\.\\s*$name$end');
    final word = RegExp('\\b$name$end');
    return {
      for (final MapEntry(key: path, value: source) in outside.entries)
        if (used.hasMatch(source)) ?_place(path),
      for (final MapEntry(key: helper, value: body) in helpers.entries)
        if (helper != name && word.hasMatch(body)) ...find(helper, seen),
    };
  }

  return {for (final key in keys) key: find(key, {})};
}

/// A plain .xlsx file: one sheet, a fixed header row, wrapped cells, and
/// Urdu and Arabic from right to left.
List<int> spreadsheet(List<List<String>> rows) {
  const escape = HtmlEscape(HtmlEscapeMode.element);
  String cell(int row, int column, String text) {
    final style = row == 0
        ? 1
        : column == 2 || column == 3
        ? 3
        : 2;
    return '<c r="${'ABCDE'[column]}${row + 1}" s="$style" t="inlineStr"><is>'
        '<t xml:space="preserve">${escape.convert(text)}</t></is></c>';
  }

  const main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  const office =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const package = 'http://schemas.openxmlformats.org/package/2006';
  const type = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
  final sheet = StringBuffer()
    ..write(
      '<worksheet xmlns="$main"><sheetViews><sheetView workbookViewId="0">',
    )
    ..write('<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" ')
    ..write('state="frozen"/></sheetView></sheetViews><cols>')
    ..write('<col min="1" max="1" width="28" customWidth="1"/>')
    ..write('<col min="2" max="4" width="46" customWidth="1"/>')
    ..write('<col min="5" max="5" width="38" customWidth="1"/></cols>')
    ..write('<sheetData>');
  for (final (r, row) in rows.indexed) {
    sheet.write('<row r="${r + 1}">');
    for (final (c, text) in row.indexed) {
      sheet.write(cell(r, c, text));
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData><autoFilter ref="A1:E${rows.length}"/></worksheet>');

  final files = {
    '[Content_Types].xml':
        '<Types xmlns="$package/content-types">'
        '<Default Extension="rels" '
        'ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Override PartName="/xl/workbook.xml" '
        'ContentType="$type.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" '
        'ContentType="$type.worksheet+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$type.styles+xml"/>'
        '</Types>',
    '_rels/.rels':
        '<Relationships xmlns="$package/relationships"><Relationship Id="rId1" '
        'Type="$office/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>',
    'xl/workbook.xml':
        '<workbook xmlns="$main" xmlns:r="$office"><sheets>'
        '<sheet name="Texts" sheetId="1" r:id="rId1"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels':
        '<Relationships xmlns="$package/relationships">'
        '<Relationship Id="rId1" Type="$office/worksheet" '
        'Target="worksheets/sheet1.xml"/>'
        '<Relationship Id="rId2" Type="$office/styles" Target="styles.xml"/>'
        '</Relationships>',
    'xl/styles.xml':
        '<styleSheet xmlns="$main"><fonts count="2">'
        '<font><sz val="12"/><name val="Arial"/></font>'
        '<font><b/><sz val="12"/><name val="Arial"/></font></fonts>'
        '<fills count="2"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill></fills>'
        '<borders count="1"><border/></borders>'
        '<cellStyleXfs count="1"><xf/></cellStyleXfs><cellXfs count="4"><xf/>'
        '<xf fontId="1" applyFont="1"/>'
        '<xf applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>'
        '<xf applyAlignment="1"><alignment horizontal="right" vertical="top" '
        'wrapText="1" readingOrder="2"/></xf></cellXfs></styleSheet>',
    'xl/worksheets/sheet1.xml': '$sheet',
  };
  final archive = Archive();
  for (final MapEntry(key: name, value: xml) in files.entries) {
    archive.addFile(
      ArchiveFile.bytes(
        name,
        utf8.encode('<?xml version="1.0" encoding="UTF-8"?>$xml'),
      ),
    );
  }
  return ZipEncoder().encode(archive);
}
