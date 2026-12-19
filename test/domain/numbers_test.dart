import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/domain/mileage.dart';
import 'package:drive_saathi/domain/numbers.dart';
import 'package:drive_saathi/domain/odometer_timeline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

CostRecord _cost(
  String id,
  DateTime at,
  int minor, {
  String currency = 'PKR',
  String vehicle = 'v',
  CostSource source = CostSource.expense,
  ExpenseCategory? category = ExpenseCategory.parking,
}) => CostRecord(
  id: id,
  vehicleId: vehicle,
  at: at,
  amountMinor: minor,
  currency: currency,
  source: source,
  category: source == CostSource.expense ? category : null,
);

Ledger _ledger(
  List<CostRecord> costs, {
  List<FillUp> fills = const [],
  List<OdometerPoint> odometer = const [],
}) => Ledger(
  vehicleIds: const ['v'],
  costs: costs,
  fillUps: {'v': fills},
  odometer: {'v': odometer},
  primaryUnits: const {'v': EnergyUnit.litre},
);

ZoneCalendar _zone(String name) => ZoneCalendar(tz.getLocation(name));

void main() {
  tzdata.initializeTimeZones();

  group('months follow the phone’s local time, not UTC', () {
    // Each case: a moment just before and just after local midnight on
    // the 1st, which is still the previous month in UTC (or the reverse).
    final cases = {
      'Asia/Karachi': (
        lastOfNov: DateTime.utc(2026, 11, 30, 18, 59), // 23:59 PKT, 30 Nov
        firstOfDec: DateTime.utc(2026, 11, 30, 19, 0), // 00:00 PKT, 1 Dec
      ),
      'Asia/Dubai': (
        lastOfNov: DateTime.utc(2026, 11, 30, 19, 59), // 23:59 GST
        firstOfDec: DateTime.utc(2026, 11, 30, 20, 0), // 00:00 GST, 1 Dec
      ),
      'Europe/London': (
        lastOfNov: DateTime.utc(2026, 11, 30, 23, 59), // GMT = UTC in winter
        firstOfDec: DateTime.utc(2026, 12, 1, 0, 0),
      ),
    };

    for (final MapEntry(key: zone, value: t) in cases.entries) {
      test(zone, () {
        final numbers = Numbers(
          _ledger([
            _cost('a', t.lastOfNov, 1000),
            _cost('b', t.firstOfDec, 2500),
          ]),
          currency: 'PKR',
          calendar: _zone(zone),
        );
        expect(numbers.month(const MonthKey(2026, 11)).totalMinor, 1000);
        expect(numbers.month(const MonthKey(2026, 12)).totalMinor, 2500);
      });
    }

    test('London in summer time: 23:30 UTC on 31 March is 1 April', () {
      final numbers = Numbers(
        _ledger([_cost('a', DateTime.utc(2026, 3, 31, 23, 30), 700)]),
        currency: 'GBP',
        calendar: _zone('Europe/London'),
      );
      // Not GBP: left out, but still placed in April.
      expect(numbers.month(const MonthKey(2026, 4)).excludedCount, 1);
      expect(numbers.month(const MonthKey(2026, 3)).excludedCount, 0);
    });

    test('a year ends at local midnight on 31 December', () {
      final numbers = Numbers(
        _ledger([
          _cost('a', DateTime.utc(2026, 12, 31, 18, 30), 100), // 23:30 PKT
          _cost('b', DateTime.utc(2026, 12, 31, 19, 30), 200), // 2027 PKT
        ]),
        currency: 'PKR',
        calendar: _zone('Asia/Karachi'),
      );
      expect(numbers.year(2026).totalMinor, 100);
      expect(numbers.year(2027).totalMinor, 200);
      expect(numbers.years(), [2027, 2026]);
    });

    test('distance and mileage use the same local months', () {
      final calendar = _zone('Asia/Dubai');
      // 21:00 UTC on 31 Oct is 1 Nov in Dubai.
      final lateOct = DateTime.utc(2026, 10, 31, 21);
      final numbers = Numbers(
        _ledger(
          const [],
          fills: [
            FillUp(
              id: 'f1',
              at: DateTime.utc(2026, 10, 10),
              odometerM: 10000000,
              fuelType: FuelType.petrol,
              quantityMilli: 30000,
              isFullTank: true,
            ),
            FillUp(
              id: 'f2',
              at: lateOct,
              odometerM: 10400000,
              fuelType: FuelType.petrol,
              quantityMilli: 32000,
              isFullTank: true,
            ),
          ],
          odometer: [
            OdometerPoint(at: DateTime.utc(2026, 10, 10), odometerM: 10000000),
            OdometerPoint(at: lateOct, odometerM: 10400000),
          ],
        ),
        currency: 'AED',
        calendar: calendar,
      );
      expect(numbers.distanceM(from: const MonthKey(2026, 11)), 400000);
      expect(numbers.distanceM(to: const MonthKey(2026, 10)), 0);
      expect(
        numbers.efficiency(from: const MonthKey(2026, 11))?.kmPerUnit,
        12.5,
      );
      expect(numbers.efficiency(to: const MonthKey(2026, 10)), isNull);
    });
  });

  group('currency rule', () {
    final calendar = _zone('Asia/Karachi');
    final at = DateTime.utc(2026, 12, 10, 7);

    test('only records in the current currency are added up', () {
      final numbers = Numbers(
        _ledger([
          _cost('pk1', at, 150000),
          _cost('ae1', at, 5000, currency: 'AED'),
          _cost('pk2', at, 250000, source: CostSource.fuel),
          _cost('ae2', at, 9000, currency: 'AED', source: CostSource.fuel),
          _cost('gb1', at, 1200, currency: 'GBP'),
        ]),
        currency: 'PKR',
        calendar: calendar,
      );
      final month = numbers.month(const MonthKey(2026, 12));
      expect(month.totalMinor, 400000);
      expect(month.fuelMinor, 250000);
      expect(month.otherMinor, 150000);
      expect(month.excludedCount, 3);
      expect(month.recordCount, 2);
    });

    test('switching currency switches which records count', () {
      final ledger = _ledger([
        _cost('pk', at, 150000),
        _cost('ae', at, 5000, currency: 'AED'),
      ]);
      final inAed = Numbers(ledger, currency: 'AED', calendar: calendar);
      final month = inAed.month(const MonthKey(2026, 12));
      expect(month.totalMinor, 5000);
      expect(month.excludedCount, 1);
    });

    test('cost per km leaves other currencies out too', () {
      final numbers = Numbers(
        _ledger(
          [_cost('pk', at, 100000), _cost('ae', at, 999999, currency: 'AED')],
          odometer: [
            OdometerPoint(at: DateTime.utc(2026, 12, 1), odometerM: 5000000),
            OdometerPoint(at: at, odometerM: 5100000),
          ],
        ),
        currency: 'PKR',
        calendar: calendar,
      );
      expect(numbers.costPerKmMinor(), 1000); // Rs 1,000 over 100 km
    });
  });

  group('distance', () {
    final calendar = _zone('Asia/Karachi');

    test('a vehicle added with a blank 0 odometer adds no distance', () {
      final numbers = Numbers(
        _ledger(
          const [],
          odometer: [
            OdometerPoint(at: DateTime.utc(2026, 12, 1), odometerM: 0),
            OdometerPoint(at: DateTime.utc(2026, 12, 5), odometerM: 41500000),
            OdometerPoint(at: DateTime.utc(2026, 12, 9), odometerM: 41800000),
          ],
        ),
        currency: 'PKR',
        calendar: calendar,
      );
      expect(numbers.distanceM(), 300000);
    });

    test('a typo lower than the highest reading adds nothing', () {
      final numbers = Numbers(
        _ledger(
          const [],
          odometer: [
            OdometerPoint(at: DateTime.utc(2026, 12, 1), odometerM: 41000000),
            OdometerPoint(at: DateTime.utc(2026, 12, 5), odometerM: 4150000),
            OdometerPoint(at: DateTime.utc(2026, 12, 9), odometerM: 41600000),
          ],
        ),
        currency: 'PKR',
        calendar: calendar,
      );
      expect(numbers.distanceM(), 600000);
    });

    test('no distance means no cost per km', () {
      final numbers = Numbers(
        _ledger([_cost('a', DateTime.utc(2026, 12, 3), 500)]),
        currency: 'PKR',
        calendar: calendar,
      );
      expect(numbers.costPerKmMinor(), isNull);
      expect(numbers.efficiency(), isNull);
    });
  });
}
