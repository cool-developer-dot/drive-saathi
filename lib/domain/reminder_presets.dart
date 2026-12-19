import 'enums.dart';

/// A reminder suggested during onboarding.
///
/// Date-based reminders start without a due date: the user sets the real date
/// (from their insurance or tax papers) on the reminders screen.
class ReminderPreset {
  const ReminderPreset({
    required this.kind,
    this.repeatDistanceM,
    this.repeatDays,
  });

  final ReminderKind kind;
  final int? repeatDistanceM;
  final int? repeatDays;

  bool get isDistanceBased => repeatDistanceM != null;
}

abstract final class ReminderPresets {
  static List<ReminderPreset> forVehicle(
    VehicleType type, {
    required ReminderKind annualTax,
  }) {
    final yearly = [
      const ReminderPreset(kind: ReminderKind.insurance, repeatDays: 365),
      ReminderPreset(kind: annualTax, repeatDays: 365),
    ];
    return switch (type) {
      VehicleType.car => [
        const ReminderPreset(
          kind: ReminderKind.oilChange,
          repeatDistanceM: 5000 * 1000,
        ),
        ...yearly,
      ],
      VehicleType.bike => [
        const ReminderPreset(
          kind: ReminderKind.oilChange,
          repeatDistanceM: 1000 * 1000,
        ),
        ...yearly,
      ],
      VehicleType.ev => [
        const ReminderPreset(
          kind: ReminderKind.service,
          repeatDistanceM: 15000 * 1000,
          repeatDays: 365,
        ),
        ...yearly,
      ],
    };
  }

  /// Kinds a driver can pick for this vehicle type: electric cars have no
  /// oil to change.
  static List<ReminderKind> kindsFor(
    VehicleType type, {
    required ReminderKind annualTax,
  }) => [
    if (type != VehicleType.ev) ReminderKind.oilChange,
    ReminderKind.service,
    ReminderKind.insurance,
    annualTax,
    if (annualTax != ReminderKind.registration) ReminderKind.registration,
    ReminderKind.custom,
  ];

  /// What the form fills in when a kind is picked: how often it repeats,
  /// by distance, by date, or both. A bike's oil is changed every 1,000 to
  /// 1,500 km; the form starts at the low end.
  static ReminderPreset defaultsFor(ReminderKind kind, VehicleType type) =>
      switch (kind) {
        ReminderKind.oilChange => ReminderPreset(
          kind: kind,
          repeatDistanceM: type == VehicleType.bike ? 1000 * 1000 : 5000 * 1000,
        ),
        ReminderKind.service => ReminderPreset(
          kind: kind,
          repeatDistanceM: switch (type) {
            VehicleType.car => 10000 * 1000,
            VehicleType.bike => 3000 * 1000,
            VehicleType.ev => 15000 * 1000,
          },
          repeatDays: type == VehicleType.bike ? 180 : 365,
        ),
        ReminderKind.insurance ||
        ReminderKind.tokenTax ||
        ReminderKind.registration => ReminderPreset(
          kind: kind,
          repeatDays: 365,
        ),
        ReminderKind.custom => ReminderPreset(kind: kind),
      };
}
