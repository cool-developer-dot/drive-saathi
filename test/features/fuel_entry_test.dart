import 'package:drive_saathi/features/fuel/fuel_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void typeAll(FuelEntry entry, FuelField field, String keys) {
  for (final key in keys.split('')) {
    entry.type(field, key);
  }
}

void main() {
  test('amount and remembered price give the quantity', () {
    final entry = FuelEntry()..setPrefilledPrice(272890);
    typeAll(entry, FuelField.amount, '5000');
    expect(entry.raw(FuelField.quantity), '18.32');
    expect(entry.isDerived(FuelField.quantity), isTrue);
    expect(entry.isDerived(FuelField.amount), isFalse);
  });

  test('amount and quantity give the price', () {
    final entry = FuelEntry();
    typeAll(entry, FuelField.amount, '8320');
    typeAll(entry, FuelField.quantity, '30.5');
    expect(entry.raw(FuelField.price), '272.79');
    expect(entry.isDerived(FuelField.price), isTrue);
  });

  test('price and quantity give the amount', () {
    final entry = FuelEntry();
    typeAll(entry, FuelField.price, '250');
    typeAll(entry, FuelField.quantity, '10');
    expect(entry.raw(FuelField.amount), '2500');
  });

  test('typing over a worked-out value replaces it', () {
    final entry = FuelEntry()..setPrefilledPrice(250000);
    typeAll(entry, FuelField.amount, '1000');
    expect(entry.raw(FuelField.quantity), '4');
    typeAll(entry, FuelField.quantity, '5');
    expect(entry.raw(FuelField.quantity), '5');
    expect(entry.raw(FuelField.price), '200');
  });

  test('clearing the amount clears only the worked-out quantity', () {
    final entry = FuelEntry()..setPrefilledPrice(250000);
    typeAll(entry, FuelField.amount, '1000');
    entry.clear(FuelField.amount);
    expect(entry.raw(FuelField.quantity), isEmpty);
    expect(entry.raw(FuelField.price), '250');
  });

  test('limits decimals and leading zeros', () {
    final entry = FuelEntry()..amountDecimals = 0;
    typeAll(entry, FuelField.amount, '0.5');
    expect(entry.raw(FuelField.amount), '5');
    typeAll(entry, FuelField.price, '1.234');
    expect(entry.raw(FuelField.price), '1.23');
    typeAll(entry, FuelField.odometer, '12.5');
    expect(entry.raw(FuelField.odometer), '125');
  });
}
