import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

/// Builds the Gather light and dark themes.
///
/// The palette is warm: a terracotta primary, a deep teal secondary and
/// cream tinted surfaces. Headings use Fraunces and body copy uses Inter.
/// Pass `useGoogleFonts: false` in tests so no fonts are fetched over the
/// network.
abstract final class AppTheme {
  static const Color seed = Color(0xFFD2603A);

  static ThemeData light({bool useGoogleFonts = true}) =>
      _build(_lightScheme, useGoogleFonts: useGoogleFonts);

  static ThemeData dark({bool useGoogleFonts = true}) =>
      _build(_darkScheme, useGoogleFonts: useGoogleFonts);

  static final ColorScheme _lightScheme =
      ColorScheme.fromSeed(
        seedColor: seed,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        secondary: const Color(0xFF1F6F6B),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFCDEBE6),
        onSecondaryContainer: const Color(0xFF0B3B38),
        surface: const Color(0xFFFFFBF7),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: const Color(0xFFFCF4EE),
        surfaceContainer: const Color(0xFFF7EDE5),
        surfaceContainerHigh: const Color(0xFFF2E6DD),
        surfaceContainerHighest: const Color(0xFFECDFD5),
      );

  static final ColorScheme _darkScheme =
      ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        secondary: const Color(0xFF8FD3CB),
        onSecondary: const Color(0xFF003733),
        secondaryContainer: const Color(0xFF1F504C),
        onSecondaryContainer: const Color(0xFFCDEBE6),
        surface: const Color(0xFF17120F),
        surfaceContainerLowest: const Color(0xFF110D0B),
        surfaceContainerLow: const Color(0xFF1F1916),
        surfaceContainer: const Color(0xFF241D1A),
        surfaceContainerHigh: const Color(0xFF2E2724),
        surfaceContainerHighest: const Color(0xFF39322E),
      );

  static TextTheme _textTheme(TextTheme base, {required bool useGoogleFonts}) {
    final tuned = base.copyWith(
      displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w600),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
      ),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
    if (!useGoogleFonts) return tuned;

    final body = GoogleFonts.interTextTheme(tuned);
    TextStyle? display(TextStyle? style) =>
        style == null ? null : GoogleFonts.fraunces(textStyle: style);
    return body.copyWith(
      displayLarge: display(tuned.displayLarge),
      displayMedium: display(tuned.displayMedium),
      displaySmall: display(tuned.displaySmall),
      headlineLarge: display(tuned.headlineLarge),
      headlineMedium: display(tuned.headlineMedium),
      headlineSmall: display(tuned.headlineSmall),
    );
  }

  static ThemeData _build(ColorScheme scheme, {required bool useGoogleFonts}) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final textTheme = _textTheme(
      base.textTheme,
      useGoogleFonts: useGoogleFonts,
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.lgAll,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        labelStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Insets.lg,
          vertical: Insets.md,
        ),
        border: const OutlineInputBorder(
          borderRadius: Radii.xlAll,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.xlAll,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: Radii.mdAll),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: Insets.lg),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        space: 1,
      ),
    );
  }
}
