import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/shared/slivers/sliver_probe.dart';
import 'package:sliverskit/shared/visualizations/viewport_extent_bar.dart';

SliverSnapshot _snapshot({
  required double remainingPaintExtent,
  required double paintExtent,
  double? layoutExtent,
  double paintOrigin = 0,
  double viewportExtent = 600,
}) {
  return SliverSnapshot(
    constraints: SliverConstraints(
      axisDirection: AxisDirection.down,
      growthDirection: GrowthDirection.forward,
      userScrollDirection: ScrollDirection.idle,
      scrollOffset: 0,
      precedingScrollExtent: 0,
      overlap: 0,
      remainingPaintExtent: remainingPaintExtent,
      crossAxisExtent: 800,
      crossAxisDirection: AxisDirection.right,
      viewportMainAxisExtent: viewportExtent,
      remainingCacheExtent: remainingPaintExtent + 250,
      cacheOrigin: 0,
    ),
    geometry: SliverGeometry(
      scrollExtent: 1000,
      paintExtent: paintExtent,
      layoutExtent: layoutExtent,
      maxPaintExtent: 1000,
      paintOrigin: paintOrigin,
    ),
  );
}

void main() {
  const Size bar = Size(300, 28);

  test('maps the paint region proportionally to the viewport', () {
    // Starts 150 px into a 600 px viewport and paints 300 px.
    final SliverSnapshot snapshot = _snapshot(
      remainingPaintExtent: 450,
      paintExtent: 300,
    );
    expect(snapshot.paintStart, 150);
    expect(
      ViewportExtentPainter.paintRegion(snapshot, bar),
      const Rect.fromLTRB(75, 0, 225, 28),
    );
    expect(
      ViewportExtentPainter.layoutRegion(snapshot, bar),
      const Rect.fromLTRB(75, 0, 225, 28),
    );
  });

  test('layout region can be shorter than the paint region', () {
    final SliverSnapshot pinned = _snapshot(
      remainingPaintExtent: 600,
      paintExtent: 80,
      layoutExtent: 0,
    );
    expect(ViewportExtentPainter.paintRegion(pinned, bar).width, 40);
    expect(ViewportExtentPainter.layoutRegion(pinned, bar).width, 0);
  });

  test('a sliver below the fold has an empty region at the far edge', () {
    final SliverSnapshot snapshot = _snapshot(
      remainingPaintExtent: 0,
      paintExtent: 0,
    );
    final Rect region = ViewportExtentPainter.paintRegion(snapshot, bar);
    expect(region.left, 300);
    expect(region.width, 0);
  });

  test('regions are clamped to the bar', () {
    final SliverSnapshot overscrolled = _snapshot(
      remainingPaintExtent: 650,
      paintExtent: 650,
    );
    final Rect region = ViewportExtentPainter.paintRegion(overscrolled, bar);
    expect(region.left, 0);
    expect(region.right, 300);
  });

  test('scale tolerates a zero or infinite viewport', () {
    expect(ViewportExtentPainter.scale(10, 0, 300), 0);
    expect(ViewportExtentPainter.scale(10, double.infinity, 300), 0);
  });

  test('shouldRepaint only when the layout changed', () {
    final SliverSnapshot a = _snapshot(
      remainingPaintExtent: 450,
      paintExtent: 300,
    );
    final SliverSnapshot same = _snapshot(
      remainingPaintExtent: 450,
      paintExtent: 300,
    );
    final SliverSnapshot different = _snapshot(
      remainingPaintExtent: 450,
      paintExtent: 200,
    );
    expect(
      ViewportExtentPainter(same).shouldRepaint(ViewportExtentPainter(a)),
      isFalse,
    );
    expect(
      ViewportExtentPainter(different).shouldRepaint(ViewportExtentPainter(a)),
      isTrue,
    );
  });
}
