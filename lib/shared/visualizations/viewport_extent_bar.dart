import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../slivers/sliver_probe.dart';

/// Draws where a sliver sits inside its viewport along the main axis.
///
/// The full width of the bar represents
/// [SliverConstraints.viewportMainAxisExtent]. On it:
///
///  * the filled region is the sliver's `paintExtent`, starting at
///    [SliverSnapshot.paintStart];
///  * the outlined region is its `layoutExtent`, the space it takes from
///    the next sliver.
///
/// For most slivers the two coincide. They separate for slivers such as
/// pinned headers, which keep painting after they stop consuming layout
/// space.
class ViewportExtentBar extends StatelessWidget {
  const ViewportExtentBar({super.key, required this.snapshot});

  final SliverSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Sliver paints ${snapshot.geometry.paintExtent.round()} of '
          '${snapshot.constraints.viewportMainAxisExtent.round()} viewport '
          'pixels',
      child: SizedBox(
        height: 28,
        width: double.infinity,
        child: CustomPaint(painter: ViewportExtentPainter(snapshot)),
      ),
    );
  }
}

/// Painter for [ViewportExtentBar]. Public so its geometry mapping can be
/// unit tested.
class ViewportExtentPainter extends CustomPainter {
  const ViewportExtentPainter(this.snapshot);

  final SliverSnapshot snapshot;

  /// Maps a main-axis [extent] in viewport pixels to bar pixels.
  static double scale(double extent, double viewportExtent, double barWidth) {
    if (viewportExtent <= 0 || !viewportExtent.isFinite) {
      return 0;
    }
    return (extent / viewportExtent * barWidth).clamp(0.0, barWidth);
  }

  /// The paint region of [snapshot] in the coordinate space of a bar of
  /// [size], clipped to the bar.
  static Rect paintRegion(SliverSnapshot snapshot, Size size) {
    return _region(snapshot, snapshot.geometry.paintExtent, size);
  }

  /// The layout region of [snapshot] in the coordinate space of a bar of
  /// [size], clipped to the bar.
  static Rect layoutRegion(SliverSnapshot snapshot, Size size) {
    return _region(snapshot, snapshot.geometry.layoutExtent, size);
  }

  static Rect _region(SliverSnapshot snapshot, double extent, Size size) {
    final double viewport = snapshot.constraints.viewportMainAxisExtent;
    final double left = scale(snapshot.paintStart, viewport, size.width);
    final double right = scale(
      snapshot.paintStart + extent,
      viewport,
      size.width,
    );
    return Rect.fromLTRB(left, 0, math.max(left, right), size.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const Radius radius = Radius.circular(4);
    final RRect track = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(track, Paint()..color = AppColors.surfaceRaised);

    canvas.save();
    canvas.clipRRect(track);
    final Rect painted = paintRegion(snapshot, size);
    if (painted.width > 0) {
      canvas.drawRect(
        painted,
        Paint()..color = AppColors.accent.withValues(alpha: 0.55),
      );
    }
    final Rect laidOut = layoutRegion(snapshot, size);
    if (laidOut.width > 0) {
      canvas.drawRect(
        laidOut.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.textPrimary,
      );
    }
    canvas.restore();

    canvas.drawRRect(
      track.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.outlineStrong,
    );
  }

  @override
  bool shouldRepaint(ViewportExtentPainter oldDelegate) {
    return !oldDelegate.snapshot.sameLayoutAs(snapshot);
  }
}
