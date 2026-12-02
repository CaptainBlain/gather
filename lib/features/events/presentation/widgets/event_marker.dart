import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/event.dart';

/// A map pin in the brand colour carrying the event's category icon. The
/// selected pin grows and switches to the inverse surface colour.
class EventMarker extends StatelessWidget {
  const EventMarker({
    required this.event,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Event event;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = selected ? colors.inverseSurface : colors.primary;
    final onFill = selected ? colors.onInverseSurface : colors.onPrimary;

    return Semantics(
      button: true,
      selected: selected,
      label: '${event.title}, ${event.venueName}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? Sizes.markerSelected / Sizes.marker : 1,
          duration: Motion.medium,
          curve: Motion.emphasised,
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: Motion.medium,
                width: Sizes.marker - Insets.sm,
                height: Sizes.marker - Insets.sm,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.surfaceContainerLowest,
                    width: Insets.xs - 1,
                  ),
                  boxShadow: context.palette.shadowMd,
                ),
                child: Icon(
                  event.category.icon,
                  size: Sizes.iconMd,
                  color: onFill,
                ),
              ),
              CustomPaint(
                size: const Size(Insets.md, Insets.sm),
                painter: _PointerPainter(fill),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) => oldDelegate.color != color;
}
