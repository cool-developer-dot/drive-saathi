import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/mileage.dart';
import 'package:flutter_test/flutter_test.dart';

const _km = 1000;
final _start = DateTime.utc(2026, 12, 1);

/// A fill-up [day] days after the start, at [km] on the meter, of [litres].
FillUp fill(
  String id,
  int day,
  int km,
  double litres, {
  bool full = true,
  bool missed = false,
  FuelType type = FuelType.petrol,
}) => FillUp(
  id: id,
  at: _start.add(Duration(days: day)),
  odometerM: km * _km,
  fuelType: type,
  quantityMilli: (litres * 1000).round(),
  isFullTank: full,
  missedPrevious: missed,
);

Map<String, double> kmPerUnit(Iterable<FillUp> fills, {List<int>? resetDays}) {
  final intervals = Mileage.intervals(
    fills,
    meterResets: [
      for (final day in resetDays ?? const <int>[])
        _start.add(Duration(days: day)),
    ],
  );
  return {
    for (final i in intervals)
      i.endFillUpId: double.parse(i.kmPerUnit.toStringAsFixed(3)),
  };
}

void main() {
  test('two full tanks give km per litre for the second', () {
    expect(kmPerUnit([fill('a', 0, 1000, 35), fill('b', 7, 1500, 40)]), {
      'b': 12.5,
    });
  });

  test('a single fill-up gives no mileage', () {
    expect(kmPerUnit([fill('a', 0, 1000, 35)]), isEmpty);
  });

  test('partial fill-ups count towards the next full tank', () {
    expect(
      kmPerUnit([
        fill('a', 0, 1000, 35),
        fill('b', 3, 1200, 10, full: false),
        fill('c', 7, 1500, 30),
      ]),
      {'c': 12.5},
    );
  });

  test('partial fill-ups before the first full tank are ignored', () {
    expect(
      kmPerUnit([
        fill('a', 0, 900, 10, full: false),
        fill('b', 2, 1000, 35),
        fill('c', 7, 1500, 40),
      ]),
      {'c': 12.5},
    );
  });

  test('a missed fill-up breaks the chain, then it starts again', () {
    expect(
      kmPerUnit([
        fill('a', 0, 1000, 35),
        fill('b', 7, 1500, 30, missed: true),
        fill('c', 14, 1900, 25),
      ]),
      {'c': 16.0},
    );
  });

  test('a missed partial fill-up also breaks the chain', () {
    expect(
      kmPerUnit([
        fill('a', 0, 1000, 35),
        fill('b', 3, 1200, 10, full: false, missed: true),
        fill('c', 7, 1500, 30),
      ]),
      isEmpty,
    );
  });

  test('mileage never spans a meter reset', () {
    expect(
      kmPerUnit(
        [
          fill('a', 0, 40000, 35),
          fill('b', 7, 500, 30),
          fill('c', 14, 900, 25),
        ],
        resetDays: [7],
      ),
      {'c': 16.0},
    );
  });

  test('a reset between two fill-ups breaks the chain', () {
    expect(
      kmPerUnit(
        [fill('a', 0, 40000, 35), fill('b', 7, 40500, 30)],
        resetDays: [3],
      ),
      isEmpty,
    );
  });

  test('editing an old fill-up changes both intervals around it', () {
    final before = [
      fill('a', 0, 1000, 30),
      fill('b', 7, 1400, 40),
      fill('c', 14, 1800, 40),
    ];
    expect(kmPerUnit(before), {'b': 10.0, 'c': 10.0});

    final edited = [before[0], fill('b', 7, 1600, 40), before[2]];
    expect(kmPerUnit(edited), {'b': 15.0, 'c': 5.0});
  });

  test('deleting a middle full tank joins its two intervals', () {
    final all = [
      fill('a', 0, 1000, 30),
      fill('b', 7, 1400, 40),
      fill('c', 14, 1800, 40),
    ];
    expect(kmPerUnit([all[0], all[2]]), {'c': 20.0});
  });

  test('fill-ups are ordered by date, not by when they were typed', () {
    expect(
      kmPerUnit([
        fill('c', 14, 1800, 40),
        fill('a', 0, 1000, 30),
        fill('b', 7, 1400, 40),
      ]),
      {'b': 10.0, 'c': 10.0},
    );
  });

  test('a full tank with no distance is skipped, not divided by', () {
    expect(kmPerUnit([fill('a', 0, 1000, 30), fill('b', 0, 1000, 5)]), isEmpty);
  });

  test('switching petrol to CNG breaks the chain', () {
    expect(
      kmPerUnit([
        fill('a', 0, 1000, 35),
        fill('b', 3, 1200, 8, type: FuelType.cng),
        fill('c', 7, 1500, 30),
      ]),
      isEmpty,
    );
  });

  test('CNG in kg and electric in kWh use their own units', () {
    final cng = Mileage.intervals([
      fill('a', 0, 1000, 8, type: FuelType.cng),
      fill('b', 4, 1150, 7.5, type: FuelType.cng),
    ]);
    expect(cng.single.unit, EnergyUnit.kilogram);
    expect(cng.single.kmPerUnit, 20);

    final ev = Mileage.intervals([
      fill('a', 0, 1000, 40, type: FuelType.electric),
      fill('b', 4, 1240, 40, type: FuelType.electric),
    ]);
    expect(ev.single.unit, EnergyUnit.kilowattHour);
    expect(ev.single.kmPerUnit, 6);
  });

  test('diesel and LPG are litres like petrol', () {
    expect(FuelType.diesel.unit, EnergyUnit.litre);
    expect(FuelType.lpg.unit, EnergyUnit.litre);
    expect(
      kmPerUnit([
        fill('a', 0, 1000, 50, type: FuelType.diesel),
        fill('b', 7, 1800, 50, type: FuelType.diesel),
      ]),
      {'b': 16.0},
    );
  });

  test('the average weighs long intervals more than short ones', () {
    final intervals = Mileage.intervals([
      fill('a', 0, 1000, 30),
      fill('b', 7, 1100, 10), // 10 km/L over 100 km
      fill('c', 14, 1900, 40), // 20 km/L over 800 km
    ]);
    expect(Mileage.average(intervals, EnergyUnit.litre), 18);
    expect(Mileage.average(intervals, EnergyUnit.kilogram), isNull);
    expect(Mileage.average(const [], EnergyUnit.litre), isNull);
  });
}
