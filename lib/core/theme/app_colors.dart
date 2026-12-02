import 'package:flutter/material.dart';

/// Hand tuned colour schemes.
///
/// One confident brand colour (terracotta), a deep teal for secondary
/// accents, an ochre tertiary, and warm neutrals instead of Material's grey.
/// The dark scheme is designed separately rather than inverted: surfaces are
/// warm charcoal and the brand colour lifts to a softer coral so it keeps
/// AA contrast on dark backgrounds.
abstract final class AppColors {
  /// The brand colour. White text on it meets WCAG AA (about 4.8:1).
  static const Color terracotta = Color(0xFFBF4E28);

  /// Fixed brand gradient for hero surfaces. It does not change with the
  /// theme, so white text on it always has enough contrast.
  static const List<Color> brandGradient = [
    Color(0xFFBF4E28),
    Color(0xFF8E3A1F),
    Color(0xFF4A2418),
  ];

  /// The demo payment card.
  static const List<Color> testCardGradient = [
    Color(0xFF2B2320),
    Color(0xFF5A3324),
    Color(0xFFBF4E28),
  ];

  /// The chip on the demo payment card.
  static const List<Color> cardChipGradient = [
    Color(0xFFF3D48B),
    Color(0xFFC9A04E),
  ];

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: terracotta,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDCCB),
    onPrimaryContainer: Color(0xFF3A1204),
    secondary: Color(0xFF1F6F6B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCDEBE6),
    onSecondaryContainer: Color(0xFF0B3B38),
    tertiary: Color(0xFF85560A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFE2B0),
    onTertiaryContainer: Color(0xFF2C1A00),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFFFAF6),
    onSurface: Color(0xFF241A15),
    onSurfaceVariant: Color(0xFF5E5049),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFCF3EE),
    surfaceContainer: Color(0xFFF7ECE5),
    surfaceContainerHigh: Color(0xFFF1E5DD),
    surfaceContainerHighest: Color(0xFFEBDDD4),
    outline: Color(0xFF8F7F76),
    outlineVariant: Color(0xFFE6D7CE),
    inverseSurface: Color(0xFF382E29),
    onInverseSurface: Color(0xFFFBEEE8),
    inversePrimary: Color(0xFFFFB59A),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: terracotta,
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFAE8F),
    onPrimary: Color(0xFF561C06),
    primaryContainer: Color(0xFF7A2E14),
    onPrimaryContainer: Color(0xFFFFDCCB),
    secondary: Color(0xFF8FD3CB),
    onSecondary: Color(0xFF003733),
    secondaryContainer: Color(0xFF1F504C),
    onSecondaryContainer: Color(0xFFCDEBE6),
    tertiary: Color(0xFFF3BD6E),
    onTertiary: Color(0xFF482900),
    tertiaryContainer: Color(0xFF674000),
    onTertiaryContainer: Color(0xFFFFDDB0),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF16110E),
    onSurface: Color(0xFFF2E4DC),
    onSurfaceVariant: Color(0xFFD6C3B9),
    surfaceContainerLowest: Color(0xFF100C0A),
    surfaceContainerLow: Color(0xFF1E1814),
    surfaceContainer: Color(0xFF231C18),
    surfaceContainerHigh: Color(0xFF2D2622),
    surfaceContainerHighest: Color(0xFF38302C),
    outline: Color(0xFFA08D84),
    outlineVariant: Color(0xFF4A3D37),
    inverseSurface: Color(0xFFF2E4DC),
    onInverseSurface: Color(0xFF382E29),
    inversePrimary: terracotta,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFFFFAE8F),
  );
}
