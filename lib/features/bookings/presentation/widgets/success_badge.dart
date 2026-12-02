import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';

/// A celebratory tick: the disc springs in, the check mark draws itself and
/// a ring of small dots bursts outwards.
class SuccessBadge extends StatelessWidget {
  const SuccessBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final burstColors = [
      context.colors.primary,
      context.colors.secondary,
      context.colors.tertiary,
    ];
    return Semantics(
      label: 'Booking confirmed',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.celebrate,
        builder: (context, t, _) {
          final disc = Motion.spring.transform((t / 0.7).clamp(0, 1));
          final tick = Curves.easeOut.transform(
            ((t - 0.35) / 0.45).clamp(0, 1),
          );
          final burst = Curves.easeOut.transform(((t - 0.2) / 0.8).clamp(0, 1));
          return SizedBox.square(
            dimension: Sizes.successBadge * 1.6,
            child: CustomPaint(
              painter: _BurstPainter(progress: burst, colors: burstColors),
              child: Center(
                child: Transform.scale(
                  scale: disc,
                  child: Container(
                    width: Sizes.successBadge,
                    height: Sizes.successBadge,
                    decoration: BoxDecoration(
                      color: palette.success,
                      shape: BoxShape.circle,
                      boxShadow: context.palette.shadowMd,
                    ),
                    child: CustomPaint(
                      painter: _TickPainter(
                        progress: tick,
                        color: palette.onSuccess,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.085
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  static const _dots = 12;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final centre = size.center(Offset.zero);
    final start = size.shortestSide * 0.32;
    final end = size.shortestSide * 0.5;
    final radius = start + (end - start) * progress;
    for (var i = 0; i < _dots; i++) {
      final angle = i * 2 * math.pi / _dots;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 1 - progress);
      canvas.drawCircle(
        centre + Offset(math.cos(angle), math.sin(angle)) * radius,
        (i.isEven ? Insets.xs : Insets.xs * 0.6) * (1.4 - progress * 0.6),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
