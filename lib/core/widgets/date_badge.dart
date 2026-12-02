import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// A small calendar tile showing month and day, laid over event artwork.
class DateBadge extends StatelessWidget {
  const DateBadge({required this.date, this.compact = false, super.key});

  final DateTime date;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final month = DateFormat('MMM').format(date).toUpperCase();
    return Semantics(
      label: DateFormat('d MMMM').format(date),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Insets.sm : Insets.md,
          vertical: compact ? Insets.xs : Insets.sm,
        ),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest.withValues(
            alpha: Opacities.high,
          ),
          borderRadius: compact ? Radii.smAll : Radii.mdAll,
          boxShadow: context.palette.shadowSm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              month,
              style: context.text.labelSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
            Text(
              '${date.day}',
              style:
                  (compact
                          ? context.text.titleMedium
                          : context.text.headlineSmall)
                      ?.copyWith(height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}
