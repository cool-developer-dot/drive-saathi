import 'package:drive_saathi/core/widgets/trend_line_chart.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/domain/numbers.dart';
import 'package:drive_saathi/domain/odometer_timeline.dart';
import 'package:drive_saathi/features/reports/report_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const km = 1000;

CostRecord _cost(
  String id,
  DateTime at,
  int minor, {
  String vehicle = 'car',
  String currency = 'PKR',
  CostSource source = CostSource.expense,
  ExpenseCategory? category,
}) => CostRecord(
  id: id,
  vehicleId: vehicle,
  at: at,
  amountMinor: minor,
  currency: currency,
  source: source,
  category: source == CostSource.expense ? category : null,
);

void main() {
  late LocalCalendar karachi;
  setUpAll(() {
    tzdata.initializeTimeZones();
    karachi = ZoneCalendar(tz.getLocation('Asia/Karachi'));
  });

  group('periods', () {
    const dec = MonthKey(2026, 12);
    const jan = MonthKey(2027, 1);

    test('6 and 12 months end with this month', () {
      final six = ReportRange.of(ReportPeriod.last6Months, dec);
      expect((six.from, six.to), (const MonthKey(2026, 7), dec));
      expect(six.months, hasLength(6));
      final twelve = ReportRange.of(ReportPeriod.last12Months, jan);
      expect(twelve.from, const MonthKey(2026, 2));
      expect(twelve.months, hasLength(12));
      expect(twelve.months.last, jan);
    });

    test('this year runs from January; in January it is one month', () {
      final r = ReportRange.of(ReportPeriod.thisYear, jan);
      expect(r.months, [jan]);
      expect(ReportRange.of(ReportPeriod.thisYear, dec).months, hasLength(12));
    });

    test('last year is January to December of the year before', () {
      final r = ReportRange.of(ReportPeriod.lastYear, jan);
      expect(
        (r.from, r.to),
        (const MonthKey(2026, 1), const MonthKey(2026, 12)),
      );
    });
  });

  test('donut slices group the spending groups', () {
    expect(ReportSlice.of(SpendGroup.fuel), ReportSlice.fuel);
    expect(ReportSlice.of(SpendGroup.maintenance), ReportSlice.maintenance);
    expect(ReportSlice.of(SpendGroup.insurance), ReportSlice.insuranceTax);
    expect(ReportSlice.of(SpendGroup.taxes), ReportSlice.insuranceTax);
    expect(ReportSlice.of(SpendGroup.tollsParking), ReportSlice.other);
    expect(ReportSlice.of(SpendGroup.fines), ReportSlice.other);
    expect(ReportSlice.of(SpendGroup.other), ReportSlice.other);
  });

  group('report numbers', () {
    // Times are 10:00 Karachi (05:00 UTC).
    DateTime at(int y, int m, int d) => DateTime.utc(y, m, d, 5);
    final ledger = Ledger(
      vehicleIds: const ['car', 'bike'],
      costs: [
        _cost('f1', at(2026, 11, 2), 500000, source: CostSource.fuel),
        _cost('f2', at(2026, 12, 3), 400000, source: CostSource.fuel),
        _cost('s1', at(2026, 12, 5), 650000, source: CostSource.service),
        _cost(
          'i1',
          at(2026, 12, 6),
          200000,
          category: ExpenseCategory.insurance,
        ),
        _cost(
          't1',
          at(2026, 12, 7),
          100000,
          category: ExpenseCategory.tokenTax,
        ),
        _cost('p1', at(2026, 12, 8), 5000, category: ExpenseCategory.parking),
        _cost('c1', at(2026, 12, 9), 20000, category: ExpenseCategory.challan),
        _cost(
          'b1',
          at(2026, 12, 9),
          109200,
          vehicle: 'bike',
          source: CostSource.fuel,
        ),
        _cost('old', at(2025, 6, 1), 300000, category: ExpenseCategory.repair),
        _cost(
          'usd',
          at(2026, 12, 10),
          5000,
          currency: 'USD',
          category: ExpenseCategory.other,
        ),
      ],
      fillUps: const {'car': [], 'bike': []},
      odometer: {
        'car': [
          OdometerPoint(at: at(2026, 11, 1), odometerM: 40000 * km),
          OdometerPoint(at: at(2026, 11, 30), odometerM: 40600 * km),
          OdometerPoint(at: at(2026, 12, 20), odometerM: 41400 * km),
        ],
        'bike': const [],
      },
      primaryUnits: const {'car': EnergyUnit.litre, 'bike': EnergyUnit.litre},
    );
    late Numbers numbers;
    setUp(() => numbers = Numbers(ledger, currency: 'PKR', calendar: karachi));

    ReportData car(ReportPeriod p) => ReportData(
      numbers,
      vehicleId: 'car',
      range: ReportRange.of(p, const MonthKey(2026, 12)),
    );

    test('totals, slices and the other-currency count', () {
      final r = car(ReportPeriod.last6Months);
      expect(r.totals.totalMinor, 1875000);
      expect(r.slices, {
        ReportSlice.fuel: 900000,
        ReportSlice.maintenance: 650000,
        ReportSlice.insuranceTax: 300000,
        ReportSlice.other: 25000,
      });
      expect(r.totals.excludedCount, 1);
    });

    test('all vehicles adds the bike', () {
      final all = ReportData(
        numbers,
        range: ReportRange.of(
          ReportPeriod.last6Months,
          const MonthKey(2026, 12),
        ),
      );
      expect(all.totals.totalMinor, 1875000 + 109200);
      expect(all.slices[ReportSlice.fuel], 900000 + 109200);
    });

    test('month by month, with empty months', () {
      final r = car(ReportPeriod.last6Months);
      expect(r.months.map((m) => m.totals.totalMinor), [
        0, 0, 0, 0, 500000, 1375000, //
      ]);
    });

    test('cost per km per month, null where nothing was driven', () {
      final r = car(ReportPeriod.last6Months);
      // Nov: 5,000 rupees over 600 km; Dec: 13,750 over 800 km.
      expect(r.costPerKmByMonth.sublist(0, 4), everyElement(isNull));
      expect(r.costPerKmByMonth[4], closeTo(500000 / 600, 1e-9));
      expect(r.costPerKmByMonth[5], closeTo(1375000 / 800, 1e-9));
      expect(r.distanceM, 1400 * km);
      expect(r.costPerKmMinor, closeTo(1875000 / 1400, 1e-9));
    });

    test('year by year, newest first, other currency left out', () {
      final r = car(ReportPeriod.last6Months);
      expect(r.years.map((y) => (y.year, y.totals.totalMinor)), [
        (2026, 1875000),
        (2025, 300000),
      ]);
      expect(r.years.last.costPerKmMinor, isNull);
    });

    test('last year shows only last year', () {
      final r = car(ReportPeriod.lastYear);
      expect(r.totals.totalMinor, 300000);
      expect(r.slices[ReportSlice.maintenance], 300000);
      expect(r.months, hasLength(12));
    });
  });

  group('axis scale', () {
    test('round steps around the values', () {
      expect(niceScale(30.7, 31.8), (30.0, 32.0, 1.0));
      expect(niceScale(9.2, 14.6), (5.0, 15.0, 5.0));
    });

    test('a single value sits between round lines', () {
      final (min, max, step) = niceScale(12.5, 12.5);
      expect((min, max, step), (10.0, 14.0, 2.0));
      expect(12.5 > min && 12.5 < max, isTrue);
    });

    test('axis labels carry only the decimals the step needs', () {
      expect(stepDecimals(20), 0);
      expect(stepDecimals(1), 0);
      expect(stepDecimals(2.5), 1);
      expect(stepDecimals(0.5), 1);
      expect(stepDecimals(0.25), 2);
    });

    test('never below zero', () {
      expect(niceScale(0.4, 1.0).$1, 0);
    });
  });
}
