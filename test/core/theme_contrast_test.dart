import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/theme/app_colors.dart';
import 'package:gather/core/theme/app_palette.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, scheme, palette) in [
    ('light', AppColors.light, AppPalette.light),
    ('dark', AppColors.dark, AppPalette.dark),
  ]) {
    group('$name theme meets WCAG AA for text', () {
      final pairs = {
        'onPrimary on primary': (scheme.onPrimary, scheme.primary),
        'onSurface on surface': (scheme.onSurface, scheme.surface),
        'onSurfaceVariant on surface': (
          scheme.onSurfaceVariant,
          scheme.surface,
        ),
        'onSurfaceVariant on container high': (
          scheme.onSurfaceVariant,
          scheme.surfaceContainerHigh,
        ),
        'primary on surface': (scheme.primary, scheme.surface),
        'onPrimaryContainer on primaryContainer': (
          scheme.onPrimaryContainer,
          scheme.primaryContainer,
        ),
        'onSecondaryContainer on secondaryContainer': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'onTertiaryContainer on tertiaryContainer': (
          scheme.onTertiaryContainer,
          scheme.tertiaryContainer,
        ),
        'onInverseSurface on inverseSurface': (
          scheme.onInverseSurface,
          scheme.inverseSurface,
        ),
        'onErrorContainer on errorContainer': (
          scheme.onErrorContainer,
          scheme.errorContainer,
        ),
        'onSuccessContainer on successContainer': (
          palette.onSuccessContainer,
          palette.successContainer,
        ),
        'onWarningContainer on warningContainer': (
          palette.onWarningContainer,
          palette.warningContainer,
        ),
        'onSuccess on success': (palette.onSuccess, palette.success),
      };
      pairs.forEach((label, pair) {
        test(label, () {
          expect(_contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        });
      });
    });
  }

  test('white text on the brand gradient meets AA', () {
    for (final color in AppColors.brandGradient) {
      expect(_contrast(Colors.white, color), greaterThanOrEqualTo(4.5));
    }
  });
}
