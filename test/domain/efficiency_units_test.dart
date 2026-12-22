import 'package:drive_saathi/core/format/app_formatters.dart';
import 'package:drive_saathi/domain/country/currency.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:flutter_test/flutter_test.dart';

AppFormatters formatters(DistanceUnit distance, EfficiencyUnit efficiency) =>
    AppFormatters(
      languageCode: 'en',
      currency: CurrencyInfo.of('PKR'),
      distanceUnit: distance,
      efficiencyUnit: efficiency,
      digitStyle: DigitStyle.western,
    );

void main() {
  test('litres follow the chosen unit', () {
    final kmL = formatters(DistanceUnit.km, EfficiencyUnit.kmPerLitre);
    final l100 = formatters(DistanceUnit.km, EfficiencyUnit.litresPer100Km);
    final us = formatters(DistanceUnit.mi, EfficiencyUnit.mpgUs);
    final uk = formatters(DistanceUnit.mi, EfficiencyUnit.mpgUk);
    expect(kmL.efficiencyFor(12.5, EnergyUnit.litre), '12.5\u00A0km/L');
    expect(l100.efficiencyFor(12.5, EnergyUnit.litre), '8.0\u00A0L/100 km');
    expect(us.efficiencyFor(12.5, EnergyUnit.litre), '29.4\u00A0MPG (US)');
    expect(uk.efficiencyFor(12.5, EnergyUnit.litre), '35.3\u00A0MPG (UK)');
  });

  test('CNG is per kg and electric per kWh, never MPG', () {
    final kmL = formatters(DistanceUnit.km, EfficiencyUnit.kmPerLitre);
    final l100 = formatters(DistanceUnit.km, EfficiencyUnit.litresPer100Km);
    final us = formatters(DistanceUnit.mi, EfficiencyUnit.mpgUs);
    expect(kmL.efficiencyFor(20, EnergyUnit.kilogram), '20.0\u00A0km/kg');
    expect(kmL.efficiencyFor(6, EnergyUnit.kilowattHour), '6.0\u00A0km/kWh');
    expect(l100.efficiencyFor(20, EnergyUnit.kilogram), '5.0\u00A0kg/100 km');
    expect(
      l100.efficiencyFor(6.25, EnergyUnit.kilowattHour),
      '16.0\u00A0kWh/100 km',
    );
    expect(
      us.efficiencyFor(6.4373, EnergyUnit.kilowattHour),
      '4.0\u00A0mi/kWh',
    );
    expect(us.efficiencyFor(6, EnergyUnit.kilogram), contains('mi/kg'));
  });

  test('each fuel is bought in its own unit', () {
    expect(FuelType.petrol.unit, EnergyUnit.litre);
    expect(FuelType.diesel.unit, EnergyUnit.litre);
    expect(FuelType.lpg.unit, EnergyUnit.litre);
    expect(FuelType.cng.unit, EnergyUnit.kilogram);
    expect(FuelType.electric.unit, EnergyUnit.kilowattHour);
  });

  test('miles and km convert both ways', () {
    expect(UnitConversions.displayToKm(100, DistanceUnit.mi), 160.9344);
    expect(UnitConversions.kmToDisplay(160.9344, DistanceUnit.mi), 100);
    expect(UnitConversions.displayToKm(100, DistanceUnit.km), 100);
  });
}
