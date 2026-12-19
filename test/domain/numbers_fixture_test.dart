import 'dart:io';

import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/expense_repository.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/ledger_repository.dart';
import 'package:drive_saathi/data/repositories/odometer_repository.dart';
import 'package:drive_saathi/data/repositories/service_repository.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/domain/numbers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../helpers/sample_data.dart';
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
    await _saveFixture(db, idOf);
    final ledger = await LedgerRepository(db).load();
    numbers = Numbers(
      ledger,
      currency: 'PKR',
      calendar: ZoneCalendar(tz.getLocation('Asia/Karachi')),
    );
  });

  final expected = _readCsv('test/fixtures/week3_numbers_expected.csv');

  test('the fixture has every case the exit check names', () {
    final logs = _readCsv('test/fixtures/week3_numbers.csv');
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
    final metric = row['metric']!;
    final vehicle = row['vehicle'] == 'ALL' ? null : row['vehicle'];
    final period = row['period']!;
    final value = row['value']!;

    test('$metric, ${row['vehicle']}, $period = $value', () {
      final vehicleId = vehicle == null ? null : idOf[vehicle];
      final (from, to) = _period(period);
      PeriodTotals totals() =>
          numbers.totals(vehicleId: vehicleId, from: from, to: to);

      switch (metric) {
        case 'total_minor':
          expect(totals().totalMinor, int.parse(value));
        case 'fuel_minor':
          expect(totals().fuelMinor, int.parse(value));
        case 'other_minor':
          expect(totals().otherMinor, int.parse(value));
        case 'excluded':
          expect(totals().excludedCount, int.parse(value));
        case 'distance_m':
          expect(
            numbers.distanceM(vehicleId: vehicleId, from: from, to: to),
            int.parse(value),
          );
        case 'cost_per_km_minor':
          final actual = numbers.costPerKmMinor(
            vehicleId: vehicleId,
            from: from,
            to: to,
          );
          if (value == 'none') {
            expect(actual, isNull);
          } else {
            final [num, den] = value.split('/').map(int.parse).toList();
            // Both are the correctly rounded value of the same fraction.
            expect(actual, num / den);
          }
        case 'eff_distance_m':
          expect(
            numbers
                    .efficiency(vehicleId: vehicleId, from: from, to: to)
                    ?.distanceM ??
                0,
            int.parse(value),
          );
        case 'eff_quantity_milli':
          expect(
            numbers
                    .efficiency(vehicleId: vehicleId, from: from, to: to)
                    ?.quantityMilli ??
                0,
            int.parse(value),
          );
        case 'interval':
          final interval = numbers
              .intervals(vehicleId!)
              .where((i) => i.endFillUpId == idOf[period])
              .single;
          expect('${interval.distanceM}/${interval.quantityMilli}', value);
        default:
          final group = RegExp(r'^group_(\w+)_minor$').firstMatch(metric);
          expect(group, isNotNull, reason: 'unknown metric $metric');
          final name = SpendGroup.values.byName(group!.group(1)!);
          expect(totals().byGroup[name] ?? 0, int.parse(value));
      }
    });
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

(MonthKey?, MonthKey?) _period(String period) {
  if (period == 'all' || period.startsWith('C') || period.startsWith('B')) {
    return (null, null);
  }
  final parts = period.split('-').map(int.parse).toList();
  if (parts.length == 1) {
    return (MonthKey(parts[0], 1), MonthKey(parts[0], 12));
  }
  final month = MonthKey(parts[0], parts[1]);
  return (month, month);
}

List<Map<String, String>> _readCsv(String path) {
  final lines = File(path)
      .readAsLinesSync()
      .where((line) => line.trim().isNotEmpty)
      .toList();
  final header = lines.first.split(',');
  return [
    for (final line in lines.skip(1))
      () {
        final cells = line.split(',');
        if (cells.length != header.length) {
          throw FormatException('expected ${header.length} cells', line);
        }
        return {for (var i = 0; i < header.length; i++) header[i]: cells[i]};
      }(),
  ];
}

/// "9551.15" with [scale] 2 is 955115: exact, with no floating point.
int _scaled(String text, int scale) {
  final [whole, fraction] = text.contains('.') ? text.split('.') : [text, ''];
  return int.parse(whole) * _pow10(scale) +
      int.parse(fraction.padRight(scale, '0').substring(0, scale));
}

int _pow10(int n) => n == 0 ? 1 : 10 * _pow10(n - 1);

/// Saves the fixture through the repositories, in file order.
Future<void> _saveFixture(AppDatabase db, Map<String, String> idOf) async {
  final vehicles = VehicleRepository(db);
  final fuel = FuelLogRepository(db, vehicles);
  final expenses = ExpenseRepository(db, vehicles);
  final services = ServiceRepository(db, vehicles);
  final odometer = OdometerRepository(db, vehicles);

  for (final r in _readCsv('test/fixtures/week3_numbers.csv')) {
    final at = DateTime.parse(r['at_utc']!);
    final vehicleId = r['vehicle']!;
    int? metres(String? km) =>
        km == null || km.isEmpty ? null : int.parse(km) * 1000;
    final amount = r['amount']!.isEmpty ? null : _scaled(r['amount']!, 2);
    final edits = {
      for (final part in r['edited_from']!.split(';'))
        if (part.trim().isNotEmpty)
          part.trim().split(' ').first: part.trim().split(' ').last,
    };

    String id;
    switch (r['type']) {
      case 'vehicle':
        await addVehicle(
          db,
          id: vehicleId,
          name: r['note']!,
          type: VehicleType.values.byName(r['category']!),
          fuel: FuelType.values.byName(r['fuel']!),
          odometerKm: int.parse(r['odometer_km']!),
          createdAt: at,
        );
        idOf[vehicleId] = vehicleId;
        continue;
      case 'fuel':
        FuelLogInput input({String? odometerKm, String? quantity, int? total}) {
          final milli = _scaled(quantity ?? r['quantity']!, 3);
          final paid = total ?? amount!;
          return FuelLogInput(
            vehicleId: vehicleId,
            filledAt: at,
            odometerM: metres(odometerKm ?? r['odometer_km'])!,
            fuelType: FuelType.values.byName(r['fuel']!),
            quantityMilli: milli,
            unitPriceMilli: (paid * 10000 / milli).round(),
            totalMinor: paid,
            currency: r['currency']!,
            isFullTank: r['full_tank'] == 'yes',
            missedPrevious: r['missed_previous'] == 'yes',
          );
        }
        if (edits.isEmpty) {
          id = await fuel.add(input());
        } else {
          // Saved first with the typo, then corrected, as a driver would.
          id = await fuel.add(
            input(
              odometerKm: edits['odometer'],
              quantity: edits['quantity'],
              total: _scaled(edits['amount']!, 2),
            ),
          );
          expect(await fuel.update(id, input()), isTrue);
        }
        if (r['deleted'] == 'yes') await fuel.delete(id);
      case 'expense':
        id = await expenses.add(
          ExpenseInput(
            vehicleId: vehicleId,
            occurredAt: at,
            category: ExpenseCategory.values.byName(r['category']!),
            amountMinor: amount!,
            currency: r['currency']!,
            odometerM: metres(r['odometer_km']),
          ),
        );
        if (r['deleted'] == 'yes') await expenses.delete(id);
      case 'service':
        id = await services.add(
          ServiceInput(
            vehicleId: vehicleId,
            performedAt: at,
            kind: ServiceKind.values.byName(r['category']!),
            odometerM: metres(r['odometer_km']),
            costMinor: amount,
            currency: amount == null ? null : r['currency'],
          ),
        );
        if (r['deleted'] == 'yes') await services.delete(id);
      case 'odometer':
        id = await odometer.add(
          OdometerInput(
            vehicleId: vehicleId,
            readAt: at,
            odometerM: metres(r['odometer_km'])!,
            meterReset: r['meter_reset'] == 'yes',
          ),
        );
        if (r['deleted'] == 'yes') await odometer.delete(id);
      default:
        fail('unknown row type ${r['type']}');
    }
    idOf[r['id']!] = id;
  }
}
