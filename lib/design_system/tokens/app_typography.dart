import 'package:flutter/widgets.dart';

/// Type scale. Outfit for display, titles and numbers; Work Sans for
/// everything you read.
///
/// Styles carry no colour: [AppText] adds it from the theme.
abstract final class AppTypography {
  static const display = 'Outfit';
  static const body = 'WorkSans';

  static const displayLarge = TextStyle(
    fontFamily: display,
    fontSize: 32,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
  static const headline = TextStyle(
    fontFamily: display,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );
  static const title = TextStyle(
    fontFamily: display,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
  );
  static const subtitle = TextStyle(
    fontFamily: body,
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
  static const bodyLarge = TextStyle(
    fontFamily: body,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );
  static const bodyStrong = TextStyle(
    fontFamily: body,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w600,
  );
  static const bodySmall = TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: body,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
  static const caption = TextStyle(
    fontFamily: body,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w500,
  );

  /// Big numbers in stat cards (average, CFU).
  static const metric = TextStyle(
    fontFamily: display,
    fontSize: 30,
    height: 1.05,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
  );
}
