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
}
