import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The type scale.
///
/// Display and headline styles use Fraunces, a soft serif with character
/// that gives the app an editorial, lifestyle feel. Everything else uses
/// Plus Jakarta Sans, a clean geometric sans that stays legible at small
/// sizes. When [useGoogleFonts] is false (tests) the same sizes and weights
/// are applied to the platform font.
abstract final class AppTypography {
  static TextTheme textTheme(Color onSurface, {required bool useGoogleFonts}) {
    TextStyle display(double size, double height, {double spacing = -0.5}) {
      final style = TextStyle(
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w600,
        letterSpacing: spacing,
        color: onSurface,
      );
      return useGoogleFonts ? GoogleFonts.fraunces(textStyle: style) : style;
    }

    TextStyle sans(
      double size,
      double height,
      FontWeight weight, {
      double spacing = 0,
    }) {
      final style = TextStyle(
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: spacing,
        color: onSurface,
      );
      return useGoogleFonts
          ? GoogleFonts.plusJakartaSans(textStyle: style)
          : style;
    }

    return TextTheme(
      displayLarge: display(52, 1.08, spacing: -1.5),
      displayMedium: display(42, 1.1, spacing: -1),
      displaySmall: display(34, 1.12, spacing: -0.75),
      headlineLarge: display(30, 1.15),
      headlineMedium: display(26, 1.2),
      headlineSmall: display(22, 1.25, spacing: -0.25),
      titleLarge: sans(20, 1.3, FontWeight.w700, spacing: -0.2),
      titleMedium: sans(16, 1.35, FontWeight.w700, spacing: -0.1),
      titleSmall: sans(14, 1.4, FontWeight.w700),
      bodyLarge: sans(16, 1.55, FontWeight.w400),
      bodyMedium: sans(14, 1.5, FontWeight.w400),
      bodySmall: sans(12, 1.45, FontWeight.w500),
      labelLarge: sans(14, 1.2, FontWeight.w700),
      labelMedium: sans(12, 1.2, FontWeight.w700, spacing: 0.1),
      labelSmall: sans(11, 1.2, FontWeight.w700, spacing: 0.6),
    );
  }
}
