import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/features/episodes/episode_02/domain/models/lab_models.dart';
import 'package:sliverskit/features/episodes/episode_02/rendering/render_sliver/protocol_geometry.dart';

SliverConstraints constraints({
  double scrollOffset = 0,
  double precedingScrollExtent = 0,
  double overlap = 0,
  double remainingPaintExtent = 600,
  double crossAxisExtent = 800,
  double viewportMainAxisExtent = 600,
  double remainingCacheExtent = 850,
  double cacheOrigin = 0,
}) {
  return SliverConstraints(
    axisDirection: AxisDirection.down,
    growthDirection: GrowthDirection.forward,
    userScrollDirection: ScrollDirection.idle,
    scrollOffset: scrollOffset,
    precedingScrollExtent: precedingScrollExtent,
    overlap: overlap,
    remainingPaintExtent: remainingPaintExtent,
    crossAxisExtent: crossAxisExtent,
    crossAxisDirection: AxisDirection.right,
    viewportMainAxisExtent: viewportMainAxisExtent,
    remainingCacheExtent: remainingCacheExtent,
    cacheOrigin: cacheOrigin,
  );
}

void main() {
  const double extent = 280;

  group('flowing geometry', () {
    test('fully visible sliver paints and lays out its whole extent', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(),
        scrollExtent: extent,
        mode: ProtocolLayoutMode.flowing,
      );
      expect(g.scrollExtent, extent);
      expect(g.paintExtent, extent);
      expect(g.layoutExtent, extent);
      expect(g.maxPaintExtent, extent);
      expect(g.hitTestExtent, extent);
      expect(g.paintExtent, g.layoutExtent);
    });

    test(
      'zero remaining paint extent paints nothing and keeps scrollExtent',
      () {
        final SliverGeometry g = ProtocolGeometry.compute(
          constraints: constraints(
            remainingPaintExtent: 0,
            remainingCacheExtent: 0,
          ),
          scrollExtent: extent,
          mode: ProtocolLayoutMode.flowing,
        );
        expect(g.scrollExtent, extent);
        expect(g.paintExtent, 0);
        expect(g.layoutExtent, 0);
        expect(g.maxPaintExtent, extent);
        expect(g.visible, isFalse);
      },
    );

    test('scrolled-out content reports zero paintExtent', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(scrollOffset: extent),
        scrollExtent: extent,
        mode: ProtocolLayoutMode.flowing,
      );
      expect(g.paintExtent, 0);
      expect(g.layoutExtent, 0);
      expect(g.scrollExtent, extent);
      expect(g.visible, isFalse);
    });

    test('partially scrolled sliver paints the remaining slice', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(scrollOffset: 80),
        scrollExtent: extent,
        mode: ProtocolLayoutMode.flowing,
      );
      expect(g.paintExtent, extent - 80);
      expect(g.layoutExtent, extent - 80);
      expect(g.hasVisualOverflow, isTrue);
    });

    test('paintExtent is capped by remainingPaintExtent', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(remainingPaintExtent: 90),
        scrollExtent: extent,
        mode: ProtocolLayoutMode.flowing,
      );
      expect(g.paintExtent, 90);
      expect(g.layoutExtent, 90);
      expect(g.maxPaintExtent, extent);
      expect(g.scrollExtent, extent);
    });

    test('maxPaintExtent stays at the natural size as constraints change', () {
      final SliverGeometry first = ProtocolGeometry.compute(
        constraints: constraints(),
        scrollExtent: extent,
        mode: ProtocolLayoutMode.flowing,
      );
      final SliverGeometry second = ProtocolGeometry.compute(
        constraints: constraints(scrollOffset: 40, remainingPaintExtent: 200),
        scrollExtent: extent,
        mode: ProtocolLayoutMode.flowing,
      );
      expect(first.maxPaintExtent, extent);
      expect(second.maxPaintExtent, extent);
      expect(second.paintExtent, lessThan(first.paintExtent));
    });

    test('layoutExtent equals paintExtent for a flowing sliver', () {
      for (final double offset in <double>[0, 40, 140, 280, 400]) {
        final SliverGeometry g = ProtocolGeometry.compute(
          constraints: constraints(scrollOffset: offset),
          scrollExtent: extent,
          mode: ProtocolLayoutMode.flowing,
        );
        expect(g.layoutExtent, g.paintExtent, reason: 'offset $offset');
      }
    });

    test('zero scrollExtent returns empty geometry', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(),
        scrollExtent: 0,
        mode: ProtocolLayoutMode.flowing,
      );
      expect(g.scrollExtent, 0);
      expect(g.paintExtent, 0);
    });
  });

  group('pinned geometry', () {
    test('at rest, paintExtent and layoutExtent agree', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(),
        scrollExtent: 72,
        mode: ProtocolLayoutMode.pinned,
      );
      expect(g.paintExtent, 72);
      expect(g.layoutExtent, 72);
      expect(g.maxScrollObstructionExtent, 72);
    });

    test('after scrolling, paintExtent stays while layoutExtent falls', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(scrollOffset: 72),
        scrollExtent: 72,
        mode: ProtocolLayoutMode.pinned,
      );
      expect(g.paintExtent, 72);
      expect(g.layoutExtent, 0);
      expect(g.maxScrollObstructionExtent, 72);
    });

    test('overlap shifts paintOrigin and reduces paintExtent', () {
      final SliverGeometry g = ProtocolGeometry.compute(
        constraints: constraints(overlap: 20, remainingPaintExtent: 80),
        scrollExtent: 72,
        mode: ProtocolLayoutMode.pinned,
      );
      expect(g.paintOrigin, 20);
      expect(g.paintExtent, 60);
    });
  });

  group('visibleRange', () {
    test('starts at scrollOffset and covers paintExtent', () {
      final ({double start, double end}) range = ProtocolGeometry.visibleRange(
        constraints: constraints(scrollOffset: 50),
        scrollExtent: extent,
      );
      expect(range.start, 50);
      expect(range.end, extent);
    });
  });
}
