import 'package:drive_saathi/domain/odometer_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

const _km = 1000;
final _start = DateTime.utc(2026, 12, 1, 9);

OdometerPoint at(int day, int km, {String? id, bool reset = false}) =>
    OdometerPoint(
      at: _start.add(Duration(days: day)),
      odometerM: km * _km,
      logId: id,
      meterReset: reset,
    );

DateTime day(int d, {int hours = 0}) =>
    _start.add(Duration(days: d, hours: hours));

void main() {
  test('the odometer is the highest value, in any order', () {
    final t = OdometerTimeline([at(5, 42500), at(0, 42000), at(3, 42300)]);
    expect(t.current, 42500 * _km);
    expect(OdometerTimeline(const []).current, isNull);
  });

  test('after a meter reset only the new meter counts', () {
    final t = OdometerTimeline([
      at(0, 42000),
      at(5, 42500),
      at(6, 100, reset: true),
      at(9, 350),
    ]);
    expect(t.current, 350 * _km);
    expect(t.meterStartAt(day(7)), day(6));
    expect(t.meterStartAt(day(2)), isNull);
  });

  test('the highest value before a date uses that date\'s meter', () {
    final t = OdometerTimeline([
      at(0, 42000),
      at(5, 42500),
      at(6, 100, reset: true),
      at(9, 350),
    ]);
    expect(t.highestUpTo(day(4)), 42000 * _km);
    expect(t.highestUpTo(day(5, hours: 1)), 42500 * _km);
    expect(t.highestUpTo(day(10)), 350 * _km);
  });

  test('an entry being edited does not warn against itself', () {
    final t = OdometerTimeline([at(0, 42000), at(5, 42900, id: 'typo')]);
    expect(t.highestUpTo(day(6)), 42900 * _km);
    expect(t.highestUpTo(day(6), excludeLogId: 'typo'), 42000 * _km);
  });

  test('average daily distance and the expected reading', () {
    final t = OdometerTimeline([at(0, 42000), at(10, 42500)]);
    expect(t.dailyDistanceM(day(10)), 50 * _km);
    expect(t.expectedAt(day(14)), 42700 * _km);
    expect(t.expectedAt(day(10)), 42500 * _km);
  });

  test('with one value, the expected reading is that value', () {
    final t = OdometerTimeline([at(0, 42000)]);
    expect(t.dailyDistanceM(day(5)), isNull);
    expect(t.expectedAt(day(5)), 42000 * _km);
    expect(OdometerTimeline(const []).expectedAt(day(5)), isNull);
  });

  test('a vehicle added without an odometer gets no suggestion', () {
    expect(OdometerTimeline([at(0, 0)]).expectedAt(day(5)), isNull);
  });

  test('values less than a day apart give no average', () {
    final t = OdometerTimeline([
      at(0, 42000),
      OdometerPoint(at: day(0, hours: 5), odometerM: 42050 * _km),
    ]);
    expect(t.dailyDistanceM(day(3)), isNull);
  });

  test('only the last 90 days count towards the average', () {
    final t = OdometerTimeline([at(0, 10000), at(100, 40000), at(110, 40500)]);
    expect(t.dailyDistanceM(day(110)), 50 * _km);
  });

  test('the average never mixes two meters', () {
    final t = OdometerTimeline([
      at(0, 42000),
      at(5, 100, reset: true),
      at(9, 300),
    ]);
    expect(t.dailyDistanceM(day(9)), 50 * _km);
    expect(t.expectedAt(day(11)), 400 * _km);
  });
}
