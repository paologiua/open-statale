import 'package:flutter/widgets.dart';

/// Type scale, all in Figtree: heavy and tight for greetings and numbers,
/// regular for everything you read.
///
/// Styles carry no colour: [AppText] adds it from the theme.
abstract final class AppTypography {
  static const family = 'Figtree';

  /// Greetings on the illustrated bands.
  static const displayLarge = TextStyle(
    fontFamily: family,
    fontSize: 50,
    height: 1.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -2,
  );
  static const headline = TextStyle(
    fontFamily: family,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
  );
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 21,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );
  static const subtitle = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
  static const bodyLarge = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w400,
  );
  static const bodyStrong = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );
  static const bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );
  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w500,
  );

  /// Big numbers in stat cards (average, CFU).
  static const metric = TextStyle(
    fontFamily: family,
    fontSize: 34,
    height: 1.05,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.2,
  );

  /// The grade of the last exam.
  static const metricMedium = TextStyle(
    fontFamily: family,
    fontSize: 50,
    height: 0.9,
    fontWeight: FontWeight.w800,
    letterSpacing: -2.2,
  );

  /// The one number of a page, on a feature card.
  static const metricLarge = TextStyle(
    fontFamily: family,
    fontSize: 68,
    height: 1.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -3.5,
  );
}
