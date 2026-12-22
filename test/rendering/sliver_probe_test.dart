import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/shared/slivers/sliver_probe.dart';

/// A 600 px tall, 800 px wide vertical viewport (the default test surface).
Widget _viewport({
  required List<Widget> slivers,
  ScrollController? controller,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: CustomScrollView(controller: controller, slivers: slivers),
  );
}

Widget _box(double height) =>
    SliverToBoxAdapter(child: SizedBox(height: height));

void main() {
  late SliverProbeController probe;
  late ScrollController scroll;

  setUp(() {
    probe = SliverProbeController();
    scroll = ScrollController();
  });

  tearDown(() {
    probe.dispose();
    scroll.dispose();
  });

  testWidgets('value is null before the first layout', (tester) async {
    expect(probe.value, isNull);
  });

  testWidgets('records the constraints and geometry of its sliver', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(
        slivers: <Widget>[
          _box(100),
          SliverProbe(controller: probe, sliver: _box(300)),
          _box(2000),
        ],
      ),
    );

    final SliverSnapshot snapshot = probe.value!;
    expect(snapshot.constraints.scrollOffset, 0);
    expect(snapshot.constraints.precedingScrollExtent, 100);
    expect(snapshot.constraints.remainingPaintExtent, 500);
    expect(snapshot.constraints.viewportMainAxisExtent, 600);
    expect(snapshot.constraints.crossAxisExtent, 800);
    expect(snapshot.geometry.scrollExtent, 300);
    expect(snapshot.geometry.paintExtent, 300);
    expect(snapshot.geometry.layoutExtent, 300);
    expect(snapshot.geometry.maxPaintExtent, 300);
    expect(snapshot.paintStart, 100);
  });

  testWidgets('tracks the sliver as it scrolls out of the viewport', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(
        controller: scroll,
        slivers: <Widget>[
          _box(100),
          SliverProbe(controller: probe, sliver: _box(300)),
          _box(2000),
        ],
      ),
    );

    // Leading edge 150 px above the viewport: half the sliver remains.
    scroll.jumpTo(250);
    await tester.pump();
    expect(probe.value!.constraints.scrollOffset, 150);
    expect(probe.value!.constraints.remainingPaintExtent, 600);
    expect(probe.value!.geometry.paintExtent, 150);
    expect(probe.value!.geometry.scrollExtent, 300);
    expect(probe.value!.geometry.visible, isTrue);

    // Exactly scrolled off: boundary where paintExtent reaches zero.
    scroll.jumpTo(400);
    await tester.pump();
    expect(probe.value!.constraints.scrollOffset, 300);
    expect(probe.value!.geometry.paintExtent, 0);
    expect(probe.value!.geometry.visible, isFalse);
  });

  testWidgets('reports zero remainingPaintExtent below the fold', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(
        slivers: <Widget>[
          _box(900),
          SliverProbe(controller: probe, sliver: _box(300)),
        ],
      ),
    );

    expect(probe.value!.constraints.remainingPaintExtent, 0);
    expect(probe.value!.constraints.scrollOffset, 0);
    expect(probe.value!.geometry.paintExtent, 0);
    expect(probe.value!.geometry.scrollExtent, 300);
  });

  testWidgets('is transparent: geometry and child position are unchanged', (
    tester,
  ) async {
    const Key target = Key('target');
    Widget build({required bool probed}) {
      const Widget sliver = SliverToBoxAdapter(
        child: SizedBox(key: target, height: 240),
      );
      return _viewport(
        controller: scroll,
        slivers: <Widget>[
          _box(130),
          if (probed)
            SliverProbe(controller: probe, sliver: sliver)
          else
            sliver,
          _box(2000),
        ],
      );
    }

    await tester.pumpWidget(build(probed: false));
    scroll.jumpTo(70);
    await tester.pump();
    final Rect plainRect = tester.getRect(find.byKey(target));
    final SliverGeometry plain = tester
        .renderObject<RenderSliver>(
          find.ancestor(
            of: find.byKey(target),
            matching: find.byType(SliverToBoxAdapter),
          ),
        )
        .geometry!;
    final double plainMaxScroll = scroll.position.maxScrollExtent;

    await tester.pumpWidget(build(probed: true));
    await tester.pump();
    expect(tester.getRect(find.byKey(target)), plainRect);
    expect(scroll.position.maxScrollExtent, plainMaxScroll);
    final SliverGeometry probed = tester
        .renderObject<RenderSliverProbe>(find.byType(SliverProbe))
        .geometry!;
    expect(probed.scrollExtent, plain.scrollExtent);
    expect(probed.paintExtent, plain.paintExtent);
    expect(probed.layoutExtent, plain.layoutExtent);
    expect(probed.maxPaintExtent, plain.maxPaintExtent);
    expect(probed.hitTestExtent, plain.hitTestExtent);
  });

  testWidgets('forwards hit tests to the probed sliver', (tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _viewport(
        slivers: <Widget>[
          SliverProbe(
            controller: probe,
            sliver: SliverToBoxAdapter(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(height: 200),
              ),
            ),
          ),
        ],
      ),
    );

    await tester.tapAt(const Offset(400, 100));
    expect(taps, 1);
    await tester.tapAt(const Offset(400, 400));
    expect(taps, 1, reason: 'outside the sliver');
  });

  testWidgets('separates paintExtent from layoutExtent for a pinned header', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(
        controller: scroll,
        slivers: <Widget>[
          SliverProbe(
            controller: probe,
            sliver: const PinnedHeaderSliver(child: SizedBox(height: 80)),
          ),
          _box(3000),
        ],
      ),
    );
    expect(probe.value!.geometry.paintExtent, 80);
    expect(probe.value!.geometry.layoutExtent, 80);

    scroll.jumpTo(500);
    await tester.pump();
    // Still painted, but no longer displacing the content after it.
    expect(probe.value!.geometry.paintExtent, 80);
    expect(probe.value!.geometry.layoutExtent, 0);
    expect(probe.value!.constraints.scrollOffset, 500);
  });

  testWidgets('does not disturb lazy child construction', (tester) async {
    final Set<int> built = <int>{};
    await tester.pumpWidget(
      _viewport(
        slivers: <Widget>[
          SliverProbe(
            controller: probe,
            sliver: SliverFixedExtentList.builder(
              itemExtent: 50,
              itemCount: 1000,
              itemBuilder: (context, index) {
                built.add(index);
                return const SizedBox.expand();
              },
            ),
          ),
        ],
      ),
    );

    expect(probe.value!.geometry.scrollExtent, 50000);
    expect(probe.value!.geometry.paintExtent, 600);
    // 600 px viewport + 250 px trailing cache = 17 items of 50 px.
    expect(built.length, 17);
  });

  group('notifications', () {
    testWidgets('are deferred until after the frame that laid out', (
      tester,
    ) async {
      final List<SchedulerPhaseRecord> calls = <SchedulerPhaseRecord>[];
      probe.addListener(
        () =>
            calls.add(SchedulerPhaseRecord(tester.binding.schedulerPhase.name)),
      );

      await tester.pumpWidget(
        _viewport(
          slivers: <Widget>[SliverProbe(controller: probe, sliver: _box(100))],
        ),
      );

      expect(calls, hasLength(1));
      expect(calls.single.phase, 'postFrameCallbacks');
    });

    testWidgets('fire once per frame and only when layout changes', (
      tester,
    ) async {
      int notifications = 0;
      probe.addListener(() => notifications++);

      await tester.pumpWidget(
        _viewport(
          controller: scroll,
          slivers: <Widget>[
            SliverProbe(controller: probe, sliver: _box(100)),
            _box(2000),
          ],
        ),
      );
      expect(notifications, 1);

      await tester.pump();
      expect(notifications, 1, reason: 'no layout happened');

      scroll.jumpTo(40);
      await tester.pump();
      expect(notifications, 2);

      // Far below the probed sliver, moving further changes nothing it sees
      // except the scroll offset, which still counts as a change.
      scroll.jumpTo(1000);
      await tester.pump();
      expect(notifications, 3);
    });

    testWidgets('a listener may call setState to rebuild a readout', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              ValueListenableBuilder<SliverSnapshot?>(
                valueListenable: probe,
                builder: (context, snapshot, _) => Text(
                  'offset=${snapshot?.constraints.scrollOffset.round()}',
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  controller: scroll,
                  slivers: <Widget>[
                    SliverProbe(controller: probe, sliver: _box(400)),
                    _box(2000),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      // The readout trails the layout by one frame.
      await tester.pump();
      expect(find.text('offset=0'), findsOneWidget);

      scroll.jumpTo(120);
      await tester.pump();
      await tester.pump();
      expect(find.text('offset=120'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('lifecycle', () {
    testWidgets('a replaced controller receives the current layout', (
      tester,
    ) async {
      final SliverProbeController second = SliverProbeController();
      addTearDown(second.dispose);

      Widget build(SliverProbeController controller) => _viewport(
        slivers: <Widget>[
          SliverProbe(controller: controller, sliver: _box(100)),
        ],
      );

      await tester.pumpWidget(build(probe));
      expect(second.value, isNull);

      await tester.pumpWidget(build(second));
      expect(second.value, isNotNull);
      expect(second.value!.geometry.scrollExtent, 100);
    });

    testWidgets('a controller disposed before the frame ends does not notify', (
      tester,
    ) async {
      final SliverProbeController local = SliverProbeController();
      int notifications = 0;
      local.addListener(() => notifications++);

      await tester.pumpWidget(
        _viewport(
          controller: scroll,
          slivers: <Widget>[
            SliverProbe(controller: local, sliver: _box(100)),
            _box(2000),
          ],
        ),
      );
      expect(notifications, 1);

      // Unmount the probe and dispose the controller while a layout is
      // still pending for the next frame.
      scroll.jumpTo(10);
      await tester.pumpWidget(const SizedBox());
      local.dispose();
      await tester.pump();
      expect(notifications, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('SliverSnapshot.sameLayoutAs', () {
    const SliverConstraints constraints = SliverConstraints(
      axisDirection: AxisDirection.down,
      growthDirection: GrowthDirection.forward,
      userScrollDirection: ScrollDirection.idle,
      scrollOffset: 0,
      precedingScrollExtent: 0,
      overlap: 0,
      remainingPaintExtent: 600,
      crossAxisExtent: 800,
      crossAxisDirection: AxisDirection.right,
      viewportMainAxisExtent: 600,
      remainingCacheExtent: 850,
      cacheOrigin: 0,
    );

    test('is true for equal constraints and geometry fields', () {
      const SliverSnapshot a = SliverSnapshot(
        constraints: constraints,
        geometry: SliverGeometry(scrollExtent: 100, paintExtent: 100),
      );
      const SliverSnapshot b = SliverSnapshot(
        constraints: constraints,
        geometry: SliverGeometry(scrollExtent: 100, paintExtent: 100),
      );
      expect(a.sameLayoutAs(b), isTrue);
    });

    test('is false when any geometry field differs', () {
      const SliverSnapshot a = SliverSnapshot(
        constraints: constraints,
        geometry: SliverGeometry(scrollExtent: 100, paintExtent: 100),
      );
      const SliverSnapshot b = SliverSnapshot(
        constraints: constraints,
        geometry: SliverGeometry(
          scrollExtent: 100,
          paintExtent: 100,
          layoutExtent: 0,
        ),
      );
      expect(a.sameLayoutAs(b), isFalse);
    });

    test('is false when constraints differ', () {
      const SliverGeometry geometry = SliverGeometry(scrollExtent: 100);
      const SliverSnapshot a = SliverSnapshot(
        constraints: constraints,
        geometry: geometry,
      );
      final SliverSnapshot b = SliverSnapshot(
        constraints: constraints.copyWith(scrollOffset: 1),
        geometry: geometry,
      );
      expect(a.sameLayoutAs(b), isFalse);
    });
  });
}

/// Records the scheduler phase in which a notification arrived.
class SchedulerPhaseRecord {
  SchedulerPhaseRecord(this.phase);

  final String phase;
}
