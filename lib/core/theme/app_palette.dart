import 'package:flutter/material.dart';

/// Brand colours that sit outside Material's [ColorScheme]: semantic success
/// and warning roles, and the shadow (elevation) tokens for each brightness.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.shadowSm,
    required this.shadowMd,
    required this.shadowLg,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  /// Resting cards.
  final List<BoxShadow> shadowSm;

  /// Raised elements such as the featured carousel and map markers.
  final List<BoxShadow> shadowMd;

  /// Floating surfaces such as bottom action bars and sheets.
  final List<BoxShadow> shadowLg;

  static const light = AppPalette(
    success: Color(0xFF2E7D4F),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD5F0DC),
    onSuccessContainer: Color(0xFF0D3A1F),
    warning: Color(0xFF9A6200),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFE6B3),
    onWarningContainer: Color(0xFF4A2F00),
    shadowSm: [
      BoxShadow(color: Color(0x0F3A1E10), blurRadius: 8, offset: Offset(0, 2)),
    ],
    shadowMd: [
      BoxShadow(color: Color(0x1A3A1E10), blurRadius: 24, offset: Offset(0, 8)),
      BoxShadow(color: Color(0x0D3A1E10), blurRadius: 4, offset: Offset(0, 1)),
    ],
    shadowLg: [
      BoxShadow(
        color: Color(0x243A1E10),
        blurRadius: 40,
        offset: Offset(0, 16),
      ),
      BoxShadow(color: Color(0x0F3A1E10), blurRadius: 8, offset: Offset(0, 2)),
    ],
  );

  static const dark = AppPalette(
    success: Color(0xFF8AD5A4),
    onSuccess: Color(0xFF00391C),
    successContainer: Color(0xFF1C4A30),
    onSuccessContainer: Color(0xFFD5F0DC),
    warning: Color(0xFFF5C46B),
    onWarning: Color(0xFF412A00),
    warningContainer: Color(0xFF5A3F0C),
    onWarningContainer: Color(0xFFFFE6B3),
    shadowSm: [
      BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2)),
    ],
    shadowMd: [
      BoxShadow(color: Color(0x59000000), blurRadius: 24, offset: Offset(0, 8)),
    ],
    shadowLg: [
      BoxShadow(
        color: Color(0x73000000),
        blurRadius: 40,
        offset: Offset(0, 16),
      ),
    ],
  );

  @override
  AppPalette copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    List<BoxShadow>? shadowSm,
    List<BoxShadow>? shadowMd,
    List<BoxShadow>? shadowLg,
  }) => AppPalette(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    shadowSm: shadowSm ?? this.shadowSm,
    shadowMd: shadowMd ?? this.shadowMd,
    shadowLg: shadowLg ?? this.shadowLg,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      shadowSm: BoxShadow.lerpList(shadowSm, other.shadowSm, t)!,
      shadowMd: BoxShadow.lerpList(shadowMd, other.shadowMd, t)!,
      shadowLg: BoxShadow.lerpList(shadowLg, other.shadowLg, t)!,
    );
  }
}
