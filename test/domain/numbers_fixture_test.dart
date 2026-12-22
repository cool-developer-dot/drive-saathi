import 'package:drive_saathi/data/repositories/ledger_repository.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/domain/numbers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../helpers/numbers_fixture.dart';
import '../helpers/test_harness.dart';

/// Week 3 exit check: km/L, cost per km and monthly totals match a
/// hand-made spreadsheet.
///
/// test/fixtures/week3_numbers.csv holds 3 months of logs for a car and a
/// bike. Its expected numbers were worked out separately, by
/// test/fixtures/week3_expected.py from written rules, never by the app's
/// code. This test saves the logs through the app's own repositories (one
/// log really is edited and one really is deleted), loads them back the way
/// the screens do, and checks every expected number, to the paisa.
void main() {
  late Numbers numbers;
  final idOf = <String, String>{};

  setUpAll(() async {
    tzdata.initializeTimeZones();
    final db = testDatabase();
    addTearDown(db.close);
    await saveNumbersFixture(db, idOf);
    final ledger = await LedgerRepository(db).load();
    numbers = Numbers(
      ledger,
      currency: 'PKR',
      calendar: ZoneCalendar(tz.getLocation('Asia/Karachi')),
    );
  });

  final expected = readFixtureCsv('test/fixtures/week3_numbers_expected.csv');

  test('the fixture has every case the exit check names', () {
    final logs = readFixtureCsv('test/fixtures/week3_numbers.csv');
    bool any(bool Function(Map<String, String>) test) => logs.any(test);
    expect(any((r) => r['full_tank'] == 'yes'), isTrue, reason: 'full');
    expect(any((r) => r['full_tank'] == 'no'), isTrue, reason: 'partial');
    expect(any((r) => r['missed_previous'] == 'yes'), isTrue);
    expect(any((r) => r['edited_from']!.isNotEmpty), isTrue);
    expect(any((r) => r['deleted'] == 'yes'), isTrue);
    expect(any((r) => r['meter_reset'] == 'yes'), isTrue);
    expect(
      any((r) => r['currency']!.isNotEmpty && r['currency'] != 'PKR'),
      isTrue,
    );
    expect({for (final r in logs) r['vehicle']}, {'V1', 'V2'});
    expect(expected, hasLength(greaterThan(200)));
  });

  for (final row in expected) {
    test(
      '${row['metric']}, ${row['vehicle']}, ${row['period']} = '
      '${row['value']}',
      () => expectFixtureNumber(numbers, row, idOf),
    );
  }

  test('no mileage interval appears that the spreadsheet lacks', () {
    for (final vehicle in ['V1', 'V2']) {
      final want = expected.where(
        (r) => r['metric'] == 'interval' && r['vehicle'] == vehicle,
      );
      expect(numbers.intervals(idOf[vehicle]!), hasLength(want.length));
    }
  });
}
