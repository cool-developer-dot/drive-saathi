import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/first_estimate.dart';
import 'package:drive_saathi/domain/phone_maker.dart';
import 'package:drive_saathi/domain/plan_limits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('day-one estimate', () {
    int cost(
      VehicleType type,
      FuelType fuel,
      int priceMilli, [
      int minor = 100,
    ]) => FirstEstimate.of(
      type: type,
      fuel: fuel,
      priceMilli: priceMilli,
      minorPerMajor: minor,
    ).costMinor;

    test('worked out by hand, then rounded to two digits', () {
      // Car: 1,000 km at 12 km/L is 83.3 L; at Rs 272.89 that is Rs 22,741.
      expect(cost(VehicleType.car, FuelType.petrol, 272890), 23000 * 100);
      // Bike: 800 km at 45 km/L is 17.8 L; at Rs 272.89 that is Rs 4,851.
      expect(cost(VehicleType.bike, FuelType.petrol, 272890), 4900 * 100);
      // EV: 1,000 km at 6.5 km/kWh is 153.8 kWh; at Rs 50 that is Rs 7,692.
      expect(cost(VehicleType.ev, FuelType.electric, 50000), 7700 * 100);
      // Small numbers keep two digits too: 83.3 L at KWD 0.085 is 7.08.
      expect(cost(VehicleType.car, FuelType.petrol, 85, 1000), 7100);
    });

    test('says what it is based on', () {
      final estimate = FirstEstimate.of(
        type: VehicleType.car,
        fuel: FuelType.cng,
        priceMilli: 210000,
        minorPerMajor: 100,
      );
      expect(estimate.kmPerMonth, 1000);
      expect(estimate.unit, EnergyUnit.kilogram);
    });
  });

  test('brands that stop apps, by the names their phones report', () {
    for (final maker in [
      'Xiaomi',
      'INFINIX',
      'INFINIX MOBILITY LIMITED',
      'TECNO MOBILE LIMITED',
      'itel',
      'OPPO',
      'realme',
      'vivo',
      'HUAWEI',
    ]) {
      expect(PhoneMaker.stopsAppsToSaveBattery(maker), isTrue, reason: maker);
    }
    for (final maker in ['samsung', 'Google', '', null, 'vivotek']) {
      expect(PhoneMaker.stopsAppsToSaveBattery(maker), isFalse, reason: maker);
    }
  });

  group('vehicle limit', () {
    int? limit({bool ads = true, bool pro = false, int unlocked = 0}) =>
        PlanLimits.vehicleLimit(
          adsSetUp: ads,
          hasPro: pro,
          freeVehicles: 3,
          unlocked: unlocked,
        );

    test('three are free, and each ad makes room for one more', () {
      expect(limit(), 3);
      expect(limit(unlocked: 2), 5);
    });

    test('no limit with Pro, or in a build that has no ads to watch', () {
      expect(limit(pro: true), isNull);
      expect(limit(ads: false), isNull);
    });
  });
}
