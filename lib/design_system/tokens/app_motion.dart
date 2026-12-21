import 'package:flutter/widgets.dart';

/// Durations and curves. Exits are faster than entrances.
abstract final class AppMotion {
  static const Duration press = Duration(milliseconds: 150);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration stagger = Duration(milliseconds: 60);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Light overshoot, only for releasing a pressed surface.
  static const Curve playful = Curves.easeOutBack;

  /// Whether the user asked the system to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
