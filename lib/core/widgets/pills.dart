import 'package:flutter/material.dart';

import '../../features/events/domain/event.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import '../utils/formatters.dart';

/// A rounded label with an optional leading icon.
class Pill extends StatelessWidget {
  const Pill({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.sm,
        vertical: Insets.xs,
      ),
      decoration: BoxDecoration(color: background, borderRadius: Radii.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: Sizes.iconXs, color: foreground),
            const SizedBox(width: Insets.xs),
          ],
          Text(
            label,
            style: context.text.labelMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

/// The ticket price, for example `£12` or `Free`.
class PriceChip extends StatelessWidget {
  const PriceChip({required this.pricePence, super.key});

  final int pricePence;

  @override
  Widget build(BuildContext context) {
    final free = pricePence == 0;
    return Pill(
      label: formatPrice(pricePence),
      background: free
          ? context.colors.secondaryContainer
          : context.colors.primaryContainer,
      foreground: free
          ? context.colors.onSecondaryContainer
          : context.colors.onPrimaryContainer,
    );
  }
}

/// Availability for an event. Turns amber when places are running low and
/// red when the event is sold out.
class SpotsPill extends StatelessWidget {
  const SpotsPill({required this.event, super.key});

  final Event event;

  /// At or below this many places, availability is shown as a warning.
  static const lowThreshold = 5;

  static bool isLow(Event event) =>
      !event.isSoldOut &&
      (event.spotsLeft <= lowThreshold || event.fillRatio >= 0.8);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = formatSpotsLeft(event.spotsLeft);
    if (event.isSoldOut) {
      return Pill(
        label: label,
        icon: Icons.block_rounded,
        background: context.colors.errorContainer,
        foreground: context.colors.onErrorContainer,
      );
    }
    if (isLow(event)) {
      return Pill(
        label: label,
        icon: Icons.local_fire_department_rounded,
        background: palette.warningContainer,
        foreground: palette.onWarningContainer,
      );
    }
    return Pill(
      label: label,
      icon: Icons.check_circle_rounded,
      background: palette.successContainer,
      foreground: palette.onSuccessContainer,
    );
  }
}
