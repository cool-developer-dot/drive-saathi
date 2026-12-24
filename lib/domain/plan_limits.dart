/// How many vehicles may be added without an ad or Pro.
abstract final class PlanLimits {
  /// The limit in force, or null for none. Vehicles already added are never
  /// taken away, whatever this says.
  static int? vehicleLimit({
    required bool adsSetUp,
    required bool hasPro,
    required int freeVehicles,
    required int unlocked,
  }) {
    // Without ads there would be no free way past the limit.
    if (!adsSetUp || hasPro) return null;
    return freeVehicles + unlocked;
  }
}
