import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../features/events/domain/event_category.dart';
import '../theme/tokens.dart';

/// Generated cover art for an event.
///
/// Until real photography exists, each event gets artwork built from its
/// category colours: a base gradient, a soft light source, a geometric
/// pattern, a large cropped icon and a fine grain. The layout of those layers
/// is driven by a seed (normally the event id) so no two cards look alike,
/// but the same event always looks the same.
class EventArtwork extends StatelessWidget {
  const EventArtwork({
    required this.category,
    required this.seed,
    this.borderRadius = BorderRadius.zero,
    this.showScrim = false,
    this.muted = false,
    super.key,
  });

  final EventCategory category;
  final String seed;
  final BorderRadius borderRadius;

  /// Darkens the bottom edge so text laid over the artwork stays legible.
  final bool showScrim;

  /// Desaturates the artwork, used for past events.
  final bool muted;

  /// A stable hash (unlike [String.hashCode]) so artwork never changes
  /// between runs.
  static int stableHash(String value) =>
      value.codeUnits.fold(17, (hash, unit) => (hash * 31 + unit) & 0x7fffffff);

  @override
  Widget build(BuildContext context) {
    final hash = stableHash(seed);
    final colors = category.gradient;
    final angle = (hash % 360) * math.pi / 180;

    Widget art = LayoutBuilder(
      builder: (context, constraints) {
        final shortest = constraints.biggest.shortestSide;
        final iconSize = shortest * 0.62;
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment(math.cos(angle), math.sin(angle)),
                  end: Alignment(-math.cos(angle), -math.sin(angle)),
                ),
              ),
            ),
            CustomPaint(
              painter: _ArtworkPainter(seed: hash, accent: colors.last),
            ),
            Align(
              alignment: Alignment(
                0.55 + (hash % 5) * 0.08,
                0.35 + (hash % 3) * 0.12,
              ),
              child: Transform.rotate(
                angle: -0.18 + (hash % 7) * 0.05,
                child: Icon(
                  category.icon,
                  size: iconSize,
                  color: Colors.white.withValues(alpha: Opacities.strong),
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: Opacities.soft),
                      blurRadius: shortest * 0.08,
                      offset: Offset(0, shortest * 0.02),
                    ),
                  ],
                ),
              ),
            ),
            if (showScrim)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.35, 1],
                    colors: [
                      Colors.black.withValues(alpha: 0),
                      Colors.black.withValues(alpha: Opacities.strong),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );

    if (muted) {
      art = ColorFiltered(
        colorFilter: const ColorFilter.matrix(_greyscale),
        child: art,
      );
    }

    return Semantics(
      image: true,
      label: '${category.label} artwork',
      child: ClipRRect(borderRadius: borderRadius, child: art),
    );
  }

  static const List<double> _greyscale = [
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

class _ArtworkPainter extends CustomPainter {
  _ArtworkPainter({required this.seed, required this.accent});

  final int seed;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final random = math.Random(seed);
    final w = size.width;
    final h = size.height;
    final longest = math.max(w, h);

    // Soft light source.
    final glowCentre = Offset(
      w * random.nextDouble(),
      h * random.nextDouble() * 0.6,
    );
    canvas.drawCircle(
      glowCentre,
      longest * 0.8,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                Colors.white.withValues(alpha: Opacities.soft),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: glowCentre, radius: longest * 0.8),
            ),
    );

    // A deeper blob in the opposite corner adds depth.
    final blobCentre = Offset(
      w - glowCentre.dx,
      h * (0.7 + random.nextDouble() * 0.4),
    );
    canvas.drawCircle(
      blobCentre,
      longest * 0.55,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                accent.withValues(alpha: Opacities.medium),
                accent.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: blobCentre, radius: longest * 0.55),
            ),
    );

    final line = Paint()
      ..color = Colors.white.withValues(alpha: Opacities.subtle)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, longest / 160);

    switch (seed % 4) {
      case 0:
        // Concentric rings radiating from off canvas.
        final centre = Offset(w * 1.05, -h * 0.1);
        for (var r = longest * 0.2; r < longest * 1.6; r += longest * 0.11) {
          canvas.drawCircle(centre, r, line);
        }
      case 1:
        // Diagonal stripes.
        final gap = longest * 0.09;
        for (var x = -h; x < w + h; x += gap) {
          canvas.drawLine(Offset(x, 0), Offset(x + h, h), line);
        }
      case 2:
        // Dot grid.
        final gap = longest * 0.075;
        final dot = Paint()
          ..color = Colors.white.withValues(alpha: Opacities.soft);
        for (var y = gap / 2; y < h; y += gap) {
          for (var x = gap / 2; x < w; x += gap) {
            canvas.drawCircle(Offset(x, y), line.strokeWidth * 1.2, dot);
          }
        }
      default:
        // Flowing waves.
        final gap = h * 0.12;
        for (var y = -gap; y < h + gap; y += gap) {
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x <= w; x += w / 24) {
            path.lineTo(
              x,
              y + math.sin(x / w * math.pi * 2 + seed) * gap * 0.35,
            );
          }
          canvas.drawPath(path, line);
        }
    }

    // Fine grain so the gradient reads more like a photo than a flat fill.
    final grainCount = (w * h / 60).clamp(0, 6000).toInt();
    final light = <Offset>[];
    final dark = <Offset>[];
    for (var i = 0; i < grainCount; i++) {
      final point = Offset(random.nextDouble() * w, random.nextDouble() * h);
      (i.isEven ? light : dark).add(point);
    }
    final grain = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPoints(
        PointMode.points,
        light,
        grain..color = Colors.white.withValues(alpha: Opacities.faint),
      )
      ..drawPoints(
        PointMode.points,
        dark,
        grain..color = Colors.black.withValues(alpha: Opacities.faint),
      );
  }

  @override
  bool shouldRepaint(_ArtworkPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.accent != accent;
}
