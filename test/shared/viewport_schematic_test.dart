import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/shared/slivers/sliver_probe.dart';
import 'package:sliverskit/shared/visualizations/viewport_schematic.dart';

const List<SchematicSliver> _slivers = <SchematicSliver>[
  SchematicSliver(name: 'a', extent: 160),
  SchematicSliver(name: 'b', extent: 200),
  SchematicSliver(name: 'c', extent: 900),
  SchematicSliver(name: 'd', extent: 520),
  SchematicSliver(name: 'e', extent: 160),
];

void main() {
  group('layoutSchematic', () {
    test('at offset zero, slivers fill the viewport in order', () {
      final List<SchematicSliverLayout> layouts = layoutSchematic(
        slivers: _slivers,
        viewportExtent: 480,
        scrollOffset: 0,
      );
      expect(layouts.map((l) => l.paintExtent), <double>[160, 200, 120, 0, 0]);
      expect(layouts.map((l) => l.remainingPaintExtent), <double>[
        480,
        320,
        120,
        0,
        0,
      ]);
      expect(layouts.map((l) => l.scrollOffset), everyElement(0));
      expect(layouts.map((l) => l.precedingScrollExtent), <double>[
        0,
        160,
        360,
        1260,
        1780,
      ]);
    });

    test('scrolled slivers report how far they are past the leading edge', () {
      final List<SchematicSliverLayout> layouts = layoutSchematic(
        slivers: _slivers,
        viewportExtent: 480,
        scrollOffset: 400,
      );
      expect(layouts[0].scrollOffset, 400);
      expect(layouts[0].paintExtent, 0);
      expect(layouts[1].scrollOffset, 240);
      expect(layouts[1].paintExtent, 0);
      expect(layouts[2].scrollOffset, 40);
      expect(layouts[2].paintExtent, 480);
    });

    test('marks slivers inside the cache region', () {
      final List<SchematicSliverLayout> layouts = layoutSchematic(
        slivers: _slivers,
        viewportExtent: 480,
        scrollOffset: 700,
        cacheExtent: 250,
      );
      // Window is [700, 1180]; with cache it is [450, 1430].
      expect(layouts.map((l) => l.inCacheRegion), <bool>[
        false,
        false,
        true,
        true,
        false,
      ]);
      expect(layouts.map((l) => l.visible), <bool>[
        false,
        false,
        true,
        false,
        false,
      ]);
    });

    test('a sliver touching the cache boundary is outside it', () {
      final List<SchematicSliverLayout> layouts = layoutSchematic(
        slivers: const <SchematicSliver>[
          SchematicSliver(name: 'a', extent: 100),
          SchematicSliver(name: 'b', extent: 5000),
        ],
        viewportExtent: 400,
        scrollOffset: 350,
        cacheExtent: 250,
      );
      expect(layouts.first.inCacheRegion, isFalse);
    });

    test('handles empty input and zero-extent slivers', () {
      expect(
        layoutSchematic(
          slivers: const <SchematicSliver>[],
          viewportExtent: 480,
          scrollOffset: 0,
        ),
        isEmpty,
      );
      final List<SchematicSliverLayout> layouts = layoutSchematic(
        slivers: const <SchematicSliver>[
          SchematicSliver(name: 'empty', extent: 0),
          SchematicSliver(name: 'b', extent: 100),
        ],
        viewportExtent: 480,
        scrollOffset: 0,
      );
      expect(layouts[0].paintExtent, 0);
      expect(layouts[0].visible, isFalse);
      expect(layouts[1].remainingPaintExtent, 480);
    });
  });

  group('maxSchematicScrollOffset', () {
    test('is content extent minus viewport extent', () {
      expect(maxSchematicScrollOffset(_slivers, 480), 1940 - 480);
    });

    test('is zero when the content fits', () {
      expect(maxSchematicScrollOffset(_slivers, 5000), 0);
    });
  });

  // The schematic is only useful if it agrees with the framework. Lay out
  // the same slivers in a real viewport and compare every derived value.
  testWidgets('agrees with RenderViewport for box slivers', (tester) async {
    const double viewportExtent = 480;
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    final List<SliverProbeController> probes = <SliverProbeController>[
      for (final SchematicSliver _ in _slivers) SliverProbeController(),
    ];
    addTearDown(() {
      for (final SliverProbeController probe in probes) {
        probe.dispose();
      }
    });

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: viewportExtent,
            child: CustomScrollView(
              controller: scroll,
              slivers: <Widget>[
                for (int i = 0; i < _slivers.length; i++)
                  SliverProbe(
                    controller: probes[i],
                    sliver: SliverToBoxAdapter(
                      child: SizedBox(height: _slivers[i].extent),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    final double maxOffset = maxSchematicScrollOffset(_slivers, viewportExtent);
    expect(scroll.position.maxScrollExtent, maxOffset);

    for (final double offset in <double>[
      0,
      1,
      159.5,
      160,
      360,
      400,
      700,
      1259,
      1300,
      maxOffset,
    ]) {
      scroll.jumpTo(offset);
      await tester.pump();
      final List<SchematicSliverLayout> model = layoutSchematic(
        slivers: _slivers,
        viewportExtent: viewportExtent,
        scrollOffset: offset,
      );
      for (int i = 0; i < _slivers.length; i++) {
        final SliverSnapshot real = probes[i].value!;
        final String where = 'sliver ${_slivers[i].name} at offset $offset';
        expect(
          model[i].scrollOffset,
          moreOrLessEquals(real.constraints.scrollOffset),
          reason: 'scrollOffset of $where',
        );
        expect(
          model[i].precedingScrollExtent,
          moreOrLessEquals(real.constraints.precedingScrollExtent),
          reason: 'precedingScrollExtent of $where',
        );
        expect(
          model[i].remainingPaintExtent,
          moreOrLessEquals(real.constraints.remainingPaintExtent),
          reason: 'remainingPaintExtent of $where',
        );
        expect(
          model[i].paintExtent,
          moreOrLessEquals(real.geometry.paintExtent),
          reason: 'paintExtent of $where',
        );
        expect(
          model[i].visible,
          real.geometry.visible,
          reason: 'visible of $where',
        );
        // A sliver has cache extent exactly when it reaches the cache region.
        expect(
          model[i].inCacheRegion,
          real.geometry.cacheExtent > 0,
          reason: 'inCacheRegion of $where',
        );
      }
    }
  });
}
