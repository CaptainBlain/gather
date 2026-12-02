import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../features/events/domain/event_category.dart';
import '../theme/tokens.dart';

/// Where the artwork is shown. Each layout places the category mark so it
/// never competes with text or badges laid over the art.
enum ArtworkLayout {
  /// Small square tiles. A date badge sits top left, so the mark goes
  /// bottom right.
  thumbnail,

  /// Featured cards. A price chip sits top right and the title fills the
  /// bottom, so the mark is small and tucked under the chip.
  card,

  /// The detail page header. No text is laid over it.
  hero,
}

/// Generated cover art for an event, drawn as a small illustration.
///
/// Until real photography exists, each event gets a scene built from its
/// category colours: a base gradient, a sun disc with a halo, a faint
/// geometric pattern, layered rolling hills, a quiet category mark and a fine
/// grain. A seed (normally the event id) varies the composition so no two
/// events look alike, while the same event always looks the same.
class EventArtwork extends StatelessWidget {
  const EventArtwork({
    required this.category,
    required this.seed,
    this.layout = ArtworkLayout.thumbnail,
    this.borderRadius = BorderRadius.zero,
    this.showScrim = false,
    this.muted = false,
    super.key,
  });

  final EventCategory category;
  final String seed;
  final ArtworkLayout layout;
  final BorderRadius borderRadius;

  /// Darkens the lower half so text laid over the artwork always reads.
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

    final (
      Alignment markAlignment,
      double markScale,
      double markOpacity,
    ) = switch (layout) {
      ArtworkLayout.thumbnail => (const Alignment(0.78, 0.72), 0.36, 0.55),
      ArtworkLayout.card => (const Alignment(0.86, -0.3), 0.24, 0.4),
      ArtworkLayout.hero => (const Alignment(0.8, -0.1), 0.26, 0.4),
    };

    Widget art = LayoutBuilder(
      builder: (context, constraints) {
        final shortest = constraints.biggest.shortestSide;
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(colors.first, Colors.white, 0.08)!,
                    colors.last,
                  ],
                  begin: Alignment(math.cos(angle) * 0.4, -1),
                  end: Alignment(-math.cos(angle) * 0.4, 1),
                ),
              ),
            ),
            CustomPaint(
              painter: _SceneArtworkPainter(
                seed: hash,
                light: colors.first,
                deep: colors.last,
              ),
            ),
            Align(
              alignment: markAlignment,
              child: Transform.rotate(
                angle: -0.12 + (hash % 5) * 0.05,
                child: Icon(
                  category.icon,
                  size: shortest * markScale,
                  color: Colors.white.withValues(alpha: markOpacity),
                ),
              ),
            ),
            if (showScrim)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 0.62, 1],
                    colors: [
                      Colors.black.withValues(alpha: 0),
                      Colors.black.withValues(alpha: Opacities.medium),
                      Colors.black.withValues(alpha: 0.85),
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

class _SceneArtworkPainter extends CustomPainter {
  _SceneArtworkPainter({
    required this.seed,
    required this.light,
    required this.deep,
  });

  final int seed;
  final Color light;
  final Color deep;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final random = math.Random(seed);
    final w = size.width;
    final h = size.height;
    final longest = math.max(w, h);

    // The pattern stays in the sky, above the hills.
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, w, h * 0.62));
    _paintPattern(canvas, size, longest);
    canvas.restore();

    // A small sun with a wide, soft halo, kept clear of the corners where
    // badges and buttons sit.
    final sun = Offset(
      w * (0.3 + random.nextDouble() * 0.3),
      h * (0.22 + random.nextDouble() * 0.14),
    );
    final sunRadius = longest * (0.08 + random.nextDouble() * 0.035);
    final haloRadius = sunRadius * 3.2;
    canvas
      ..drawCircle(
        sun,
        haloRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: Opacities.soft),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: sun, radius: haloRadius)),
      )
      ..drawCircle(
        sun,
        sunRadius,
        Paint()..color = Colors.white.withValues(alpha: Opacities.medium),
      );

    // Three layers of rolling hills, lighter at the back and deeper at the
    // front, give the art depth.
    final back = Color.lerp(light, Colors.white, 0.25)!;
    final front = Color.lerp(deep, Colors.black, 0.3)!;
    final layers = [
      (0.56, back.withValues(alpha: 0.45)),
      (0.7, Color.lerp(light, deep, 0.5)!.withValues(alpha: 0.75)),
      (0.84, front.withValues(alpha: 0.9)),
    ];
    for (var i = 0; i < layers.length; i++) {
      final (top, colour) = layers[i];
      final phase = random.nextDouble() * math.pi * 2;
      final amplitude = h * (0.05 + random.nextDouble() * 0.05);
      final waves = 0.8 + random.nextDouble() * 0.9;
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w; x += w / 32) {
        final y =
            h * top + math.sin(x / w * math.pi * 2 * waves + phase) * amplitude;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = colour);
    }

    // Fine grain so the fills read more like a print than flat colour.
    final grainCount = (w * h / 70).clamp(0, 5000).toInt();
    final lightGrain = <Offset>[];
    final darkGrain = <Offset>[];
    for (var i = 0; i < grainCount; i++) {
      final point = Offset(random.nextDouble() * w, random.nextDouble() * h);
      (i.isEven ? lightGrain : darkGrain).add(point);
    }
    final grain = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPoints(
        PointMode.points,
        lightGrain,
        grain..color = Colors.white.withValues(alpha: Opacities.faint),
      )
      ..drawPoints(
        PointMode.points,
        darkGrain,
        grain..color = Colors.black.withValues(alpha: Opacities.faint),
      );
  }

  /// A faint geometric texture in the sky, chosen by the seed.
  void _paintPattern(Canvas canvas, Size size, double longest) {
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..color = Colors.white.withValues(alpha: Opacities.faint * 1.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, longest / 220);

    switch (seed % 3) {
      case 0:
        final centre = Offset(w * 1.05, -h * 0.1);
        for (var r = longest * 0.2; r < longest * 1.4; r += longest * 0.09) {
          canvas.drawCircle(centre, r, line);
        }
      case 1:
        final gap = longest * 0.07;
        for (var x = -h; x < w + h; x += gap) {
          canvas.drawLine(Offset(x, 0), Offset(x + h, h), line);
        }
      default:
        final gap = longest * 0.07;
        final dot = Paint()
          ..color = Colors.white.withValues(alpha: Opacities.subtle);
        for (var y = gap / 2; y < h * 0.7; y += gap) {
          for (var x = gap / 2; x < w; x += gap) {
            canvas.drawCircle(Offset(x, y), line.strokeWidth, dot);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_SceneArtworkPainter oldDelegate) =>
      oldDelegate.seed != seed ||
      oldDelegate.light != light ||
      oldDelegate.deep != deep;
}
