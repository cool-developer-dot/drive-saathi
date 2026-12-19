import 'package:flutter/widgets.dart';

/// Spacing scale. Use these instead of raw numbers in layouts.
abstract final class DsSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Horizontal page padding.
  static const double page = 20;

  /// Space kept free at the bottom of tab pages for the floating nav bar.
  static const double navClearance = 120;
}

abstract final class DsRadii {
  static const double card = 24;
  static const double sheet = 28;
  static const double field = 16;
  static const double chip = 14;
  static const double pill = 999;
}

abstract final class DsMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration countUp = Duration(milliseconds: 900);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;

  /// Honours the phone's reduce-motion setting.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Glass rules from the design direction.
abstract final class DsGlass {
  static const double blurSigma = 24;

  /// Never more than two blurred surfaces on screen at once.
  static const int maxOnScreen = 2;
}
