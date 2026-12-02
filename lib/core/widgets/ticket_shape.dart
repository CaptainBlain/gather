import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A rounded rectangle with a semicircular notch cut into each side, like a
/// tear off ticket. The notches sit [stubHeight] from the bottom edge.
class TicketShape extends ShapeBorder {
  const TicketShape({
    required this.stubHeight,
    this.notchRadius = Insets.md,
    this.borderRadius = Radii.lg,
    this.side = BorderSide.none,
  });

  final double stubHeight;
  final double notchRadius;
  final double borderRadius;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)));
    final notchY = rect.bottom - math.min(stubHeight, rect.height / 2);
    final notches = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(rect.left, notchY), radius: notchRadius),
      )
      ..addOval(
        Rect.fromCircle(
          center: Offset(rect.right, notchY),
          radius: notchRadius,
        ),
      );
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => TicketShape(
    stubHeight: stubHeight * t,
    notchRadius: notchRadius * t,
    borderRadius: borderRadius * t,
    side: side.scale(t),
  );
}

/// A horizontal dashed line, used for the ticket perforation.
class DashedDivider extends StatelessWidget {
  const DashedDivider({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(color)),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = Insets.sm;
    const gap = Insets.xs + Insets.xxs;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + dash, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}
