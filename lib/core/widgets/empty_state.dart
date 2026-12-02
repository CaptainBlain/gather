import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// A friendly message for screens with nothing to show, built around a small
/// illustration: layered circles, a tilted card and the subject icon.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.xxl,
        vertical: Insets.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Illustration(icon: icon),
          const SizedBox(height: Insets.xl),
          Text(
            title,
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Insets.sm),
          Text(
            message,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: Insets.xl),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    const size = Sizes.emptyIllustration;
    final colors = context.colors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer.withValues(
                  alpha: Opacities.medium,
                ),
              ),
            ),
            Container(
              width: size * 0.72,
              height: size * 0.72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer,
              ),
            ),
            Transform.rotate(
              angle: -0.14,
              child: Container(
                width: size * 0.42,
                height: size * 0.5,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  borderRadius: Radii.mdAll,
                  boxShadow: context.palette.shadowMd,
                ),
                child: Icon(icon, size: Sizes.iconXl, color: colors.primary),
              ),
            ),
            Positioned(
              top: size * 0.12,
              right: size * 0.14,
              child: _Dot(color: colors.secondary, size: Insets.md),
            ),
            Positioned(
              bottom: size * 0.16,
              left: size * 0.1,
              child: _Dot(color: colors.tertiary, size: Insets.lg),
            ),
            Positioned(
              bottom: size * 0.08,
              right: size * 0.24,
              child: _Dot(color: colors.primary, size: Insets.sm),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
