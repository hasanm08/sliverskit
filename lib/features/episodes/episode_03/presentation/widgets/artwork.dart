import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../data/discovery_models.dart';

/// Locally painted artwork, used wherever a photograph would appear.
///
/// The episode ships no image files and makes no network requests. The
/// [RepaintBoundary] lets a card scroll or scale without repainting it.
class DiscoveryArtwork extends StatelessWidget {
  const DiscoveryArtwork(this.spec, {super.key});

  final ArtworkSpec spec;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _ArtworkPainter(spec),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// A square, rounded crop of [DiscoveryArtwork] for list rows.
class ArtworkThumbnail extends StatelessWidget {
  const ArtworkThumbnail(this.spec, {super.key, required this.size});

  final ArtworkSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: SizedBox.square(dimension: size, child: DiscoveryArtwork(spec)),
    );
  }
}

class _ArtworkPainter extends CustomPainter {
  const _ArtworkPainter(this.spec);

  final ArtworkSpec spec;

  static const Color _lamp = Color(0xFFFFD9A0);

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random random = math.Random(spec.seed);
    switch (spec.scene) {
      case ArtworkScene.coast:
        _paintCoast(canvas, size, random);
      case ArtworkScene.city:
        _paintCity(canvas, size, random);
      case ArtworkScene.dining:
        _paintDining(canvas, size, random);
      case ArtworkScene.gallery:
        _paintGallery(canvas, size, random);
      case ArtworkScene.ridge:
        _paintRidge(canvas, size, random);
    }
  }

  void _paintCoast(Canvas canvas, Size size, math.Random random) {
    final double w = size.width;
    final double h = size.height;
    final double horizon = h * 0.56;
    _fill(
      canvas,
      Offset.zero & size,
      const <Color>[Color(0xFF0E2A47), Color(0xFF2B6C8F), Color(0xFFF0A886)],
      stops: const <double>[0, 0.34, 0.58],
    );

    final Offset sun = Offset(w * (0.3 + random.nextDouble() * 0.3), h * 0.46);
    _glow(canvas, sun, h * 0.42, const Color(0xFFFFC9A0), 0.7);
    canvas.drawCircle(
      sun,
      size.shortestSide * 0.07,
      Paint()..color = const Color(0xFFFFEBD2),
    );

    _ridge(canvas, size, random, horizon, h * 0.10, const Color(0xFF35607A));
    _ridge(canvas, size, random, horizon, h * 0.05, const Color(0xFF1C4059));

    final Rect sea = Rect.fromLTRB(0, horizon, w, h);
    _fill(canvas, sea, const <Color>[
      Color(0xFF3F7F98),
      Color(0xFF123449),
      Color(0xFF081721),
    ]);
    // Reflected light widens and fades with distance from the horizon.
    for (int i = 0; i < 16; i++) {
      final double t = i / 16;
      final double half = w * (0.03 + 0.13 * t) * (0.5 + random.nextDouble());
      canvas.drawLine(
        Offset(sun.dx - half, horizon + (h - horizon) * t),
        Offset(sun.dx + half, horizon + (h - horizon) * t),
        Paint()
          ..color = const Color(0xFFFFD3B0).withValues(alpha: 0.5 * (1 - t))
          ..strokeWidth = math.max(1, h * 0.006),
      );
    }

    // The pavilion: a lit glass room on a dark pier.
    final Rect room = Rect.fromLTWH(w * 0.66, h * 0.47, w * 0.27, h * 0.10);
    _glow(canvas, room.center, w * 0.24, _lamp, 0.45);
    _fill(canvas, room, const <Color>[Color(0xFFFFE6BD), Color(0xFFF2A65E)]);
    final Paint dark = Paint()..color = const Color(0xFF0A1B27);
    for (int i = 0; i <= 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          room.left + room.width * i / 6 - w * 0.002,
          room.top,
          w * 0.004,
          room.height,
        ),
        dark,
      );
    }
    canvas
      ..drawRect(Rect.fromLTWH(w * 0.63, h * 0.455, w * 0.33, h * 0.016), dark)
      ..drawRect(Rect.fromLTRB(w * 0.56, h * 0.57, w, h * 0.59), dark);
    for (int i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * (0.6 + i * 0.09), h * 0.58, w * 0.008, h * 0.07),
        dark,
      );
    }
  }

  void _paintCity(Canvas canvas, Size size, math.Random random) {
    final double w = size.width;
    final double h = size.height;
    _fill(canvas, Offset.zero & size, const <Color>[
      Color(0xFF141B45),
      Color(0xFF4A4A8F),
      Color(0xFFD58AA0),
    ]);
    _glow(
      canvas,
      Offset(w * 0.5, h * 0.8),
      h * 0.6,
      const Color(0xFFFFB59B),
      0.5,
    );

    // Two rows of towers: a hazy one behind, a lit one in front.
    for (final bool front in <bool>[false, true]) {
      final Paint tower = Paint()
        ..color = front ? const Color(0xFF12183A) : const Color(0xFF3B3D78);
      double x = -w * 0.04;
      while (x < w) {
        final double width = w * (0.13 + random.nextDouble() * 0.10);
        final double top =
            h * ((front ? 0.40 : 0.22) + random.nextDouble() * 0.28);
        canvas.drawRect(Rect.fromLTRB(x, top, x + width, h), tower);
        if (front) {
          _windows(canvas, Rect.fromLTRB(x, top, x + width, h), random);
        }
        x += width + w * (front ? 0.025 : 0.01);
      }
    }
  }

  void _windows(Canvas canvas, Rect tower, math.Random random) {
    const int columns = 4;
    final double cell = tower.width / (columns + 1);
    for (double y = tower.top + cell; y < tower.bottom; y += cell * 1.25) {
      for (int i = 0; i < columns; i++) {
        final double brightness = random.nextDouble();
        if (brightness < 0.45) {
          continue;
        }
        canvas.drawRect(
          Rect.fromLTWH(
            tower.left + cell * (i + 0.72),
            y,
            cell * 0.55,
            cell * 0.7,
          ),
          Paint()..color = _lamp.withValues(alpha: brightness * 0.85),
        );
      }
    }
  }

  void _paintDining(Canvas canvas, Size size, math.Random random) {
    final double w = size.width;
    final double h = size.height;
    _fill(canvas, Offset.zero & size, const <Color>[
      Color(0xFF2A1512),
      Color(0xFF7A3B22),
      Color(0xFF2B140F),
    ]);

    final int lamps = 2 + random.nextInt(2);
    for (int i = 0; i < lamps; i++) {
      final Offset lamp = Offset(
        w * (i + 0.5) / lamps,
        h * (0.24 + random.nextDouble() * 0.10),
      );
      final double r = size.shortestSide * 0.10;
      _glow(canvas, lamp + Offset(0, r), h * 0.42, _lamp, 0.6);
      canvas
        ..drawLine(
          Offset(lamp.dx, 0),
          lamp,
          Paint()
            ..color = const Color(0xFF160A08)
            ..strokeWidth = math.max(1, r * 0.08),
        )
        ..drawArc(
          Rect.fromCircle(center: lamp + Offset(0, r * 0.6), radius: r),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFF1B0D0A),
        )
        ..drawOval(
          Rect.fromCenter(
            center: lamp + Offset(0, r * 0.6),
            width: r * 1.7,
            height: r * 0.36,
          ),
          Paint()..color = const Color(0xFFFFEBC8),
        );
    }

    final Rect table = Rect.fromLTRB(-w * 0.1, h * 0.66, w * 1.1, h * 1.3);
    canvas.drawOval(
      table,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFC4763F), Color(0xFF3A1B12)],
        ).createShader(table),
    );
    for (int i = 0; i < 3; i++) {
      final Rect plate = Rect.fromCenter(
        center: Offset(w * (0.22 + i * 0.28), h * (0.77 + (i % 2) * 0.03)),
        width: w * 0.20,
        height: h * 0.055,
      );
      canvas
        ..drawOval(plate, Paint()..color = const Color(0xFFF6E3CB))
        ..drawOval(
          plate.deflate(plate.height * 0.24),
          Paint()..color = const Color(0xFFDDB88F),
        );
    }
  }

  void _paintGallery(Canvas canvas, Size size, math.Random random) {
    final double w = size.width;
    final double h = size.height;
    final double floor = h * 0.78;
    _fill(canvas, Offset.zero & size, const <Color>[
      Color(0xFF23304A),
      Color(0xFF5E6E93),
    ]);
    _fill(canvas, Rect.fromLTRB(0, floor, w, h), const <Color>[
      Color(0xFF6C6480),
      Color(0xFF1F2234),
    ]);

    const List<List<Color>> canvases = <List<Color>>[
      <Color>[Color(0xFFF4B6A0), Color(0xFFB8496A)],
      <Color>[Color(0xFF9BE3D4), Color(0xFF1D7F86)],
      <Color>[Color(0xFFF7DC9C), Color(0xFFD9793F)],
      <Color>[Color(0xFFC9C2F5), Color(0xFF5B55B0)],
    ];
    final int first = random.nextInt(canvases.length);
    for (int i = 0; i < 2; i++) {
      final Rect frame = Rect.fromLTWH(
        w * (0.10 + i * 0.46),
        h * (0.20 + random.nextDouble() * 0.08),
        w * (0.32 + random.nextDouble() * 0.04),
        h * 0.40,
      );
      _glow(canvas, frame.center, frame.height, const Color(0xFFFFF1DC), 0.35);
      canvas.drawRect(
        frame.inflate(w * 0.012),
        Paint()..color = const Color(0xFFF5EFE6),
      );
      final List<Color> colors = canvases[(first + i) % canvases.length];
      canvas
        ..save()
        ..clipRect(frame);
      _fill(canvas, frame, colors);
      canvas
        ..drawCircle(
          frame.topLeft +
              Offset(
                frame.width * (0.3 + random.nextDouble() * 0.4),
                frame.height * 0.42,
              ),
          frame.shortestSide * 0.26,
          Paint()..color = colors.first.withValues(alpha: 0.9),
        )
        ..drawRect(
          Rect.fromLTRB(
            frame.left,
            frame.top + frame.height * 0.68,
            frame.right,
            frame.bottom,
          ),
          Paint()..color = colors.last,
        )
        ..restore();
    }
  }

  void _paintRidge(Canvas canvas, Size size, math.Random random) {
    final double w = size.width;
    final double h = size.height;
    _fill(canvas, Offset.zero & size, const <Color>[
      Color(0xFF1C4A5A),
      Color(0xFF7DB8A8),
      Color(0xFFF6DDA8),
    ]);
    final Offset sun = Offset(w * (0.55 + random.nextDouble() * 0.25), h * 0.3);
    _glow(canvas, sun, h * 0.4, const Color(0xFFFFF0C9), 0.8);
    canvas.drawCircle(
      sun,
      size.shortestSide * 0.08,
      Paint()..color = const Color(0xFFFFF8E6),
    );

    const List<Color> layers = <Color>[
      Color(0xFF6FA79A),
      Color(0xFF3F7F78),
      Color(0xFF1F5552),
      Color(0xFF0D2E30),
    ];
    for (int i = 0; i < layers.length; i++) {
      _ridge(
        canvas,
        size,
        random,
        h * (0.56 + i * 0.13),
        h * (0.20 - i * 0.03),
        layers[i],
        fillToBottom: true,
      );
    }
  }

  /// A rolling silhouette whose valleys sit near [baseline].
  void _ridge(
    Canvas canvas,
    Size size,
    math.Random random,
    double baseline,
    double height,
    Color color, {
    bool fillToBottom = false,
  }) {
    final double phase = random.nextDouble() * math.pi * 2;
    final double waves = 1.2 + random.nextDouble();
    final double bottom = fillToBottom ? size.height : baseline;
    final Path path = Path()..moveTo(0, bottom);
    for (int i = 0; i <= 48; i++) {
      final double t = i / 48;
      final double wave =
          0.62 * math.sin(phase + t * math.pi * 2 * waves) +
          0.26 * math.sin(phase * 2 + t * math.pi * 5 * waves);
      path.lineTo(size.width * t, baseline - height * (0.5 + 0.5 * wave));
    }
    path
      ..lineTo(size.width, bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _fill(
    Canvas canvas,
    Rect rect,
    List<Color> colors, {
    List<double>? stops,
  }) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
          stops: stops,
        ).createShader(rect),
    );
  }

  void _glow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double alpha,
  ) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          // Three stops ease the falloff, so the glow has no visible edge.
          colors: <Color>[
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.3),
            color.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_ArtworkPainter oldDelegate) => oldDelegate.spec != spec;
}
