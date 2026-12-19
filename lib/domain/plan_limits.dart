/// Limits of the free plan.
abstract final class PlanLimits {
  /// How many vehicles the free plan allows.
  static const freeVehicles = 3;

  /// Off until ads arrive (Week 5): until then nobody is limited. Turn it on
  /// here when the paid plan exists.
  static const enforceFreeVehicleLimit = false;

  /// The vehicle limit in force, or null for no limit.
  static int? get vehicleLimit => enforceFreeVehicleLimit ? freeVehicles : null;
}
