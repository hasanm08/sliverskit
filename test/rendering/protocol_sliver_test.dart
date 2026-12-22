import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/features/episodes/episode_02/domain/models/lab_models.dart';
import 'package:sliverskit/features/episodes/episode_02/rendering/render_sliver/protocol_sliver.dart';
import 'package:sliverskit/features/episodes/episode_02/rendering/sliver_proxies/protocol_recorder.dart';
import 'package:sliverskit/shared/slivers/sliver_probe.dart';

const ProtocolSliverPaint _paint = ProtocolSliverPaint(
  fill: Color(0xFF16332F),
  border: Color(0xFF134E48),
  tick: Color(0xFF2A4A46),
  label: Color(0xFF9AA8AE),
  accent: Color(0xFF2DD4BF),
);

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
  late ProtocolRecorder recorder;
  late ScrollController scroll;

  setUp(() {
    recorder = ProtocolRecorder();
    scroll = ScrollController();
  });

  tearDown(() {
    recorder.dispose();
    scroll.dispose();
  });

  ProtocolSliver sliver({
    double extent = 280,
    ProtocolLayoutMode mode = ProtocolLayoutMode.flowing,
  }) {
    return ProtocolSliver(
      scrollExtent: extent,
      mode: mode,
      paintStyle: _paint,
      recorder: recorder,
    );
  }

  testWidgets('records constraints and geometry from performLayout', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(slivers: <Widget>[_box(100), sliver(), _box(2000)]),
    );

    final SliverSnapshot snapshot = recorder.value!;
    expect(snapshot.constraints.scrollOffset, 0);
    expect(snapshot.constraints.precedingScrollExtent, 100);
    expect(snapshot.constraints.remainingPaintExtent, 500);
    expect(snapshot.constraints.viewportMainAxisExtent, 600);
    expect(snapshot.constraints.crossAxisExtent, 800);
    expect(snapshot.geometry.scrollExtent, 280);
    expect(snapshot.geometry.paintExtent, 280);
    expect(snapshot.geometry.layoutExtent, 280);
    expect(snapshot.geometry.maxPaintExtent, 280);
  });

  testWidgets('zero remaining paint extent paints nothing', (tester) async {
    await tester.pumpWidget(_viewport(slivers: <Widget>[_box(900), sliver()]));

    expect(recorder.value!.constraints.remainingPaintExtent, 0);
    expect(recorder.value!.geometry.paintExtent, 0);
    expect(recorder.value!.geometry.scrollExtent, 280);
    expect(recorder.value!.geometry.maxPaintExtent, 280);
  });

  testWidgets('scrolled-out content reports zero paintExtent', (tester) async {
    await tester.pumpWidget(
      _viewport(
        controller: scroll,
        slivers: <Widget>[sliver(extent: 300), _box(2000)],
      ),
    );

    scroll.jumpTo(300);
    await tester.pump();
    expect(recorder.value!.constraints.scrollOffset, 300);
    expect(recorder.value!.geometry.paintExtent, 0);
    expect(recorder.value!.geometry.visible, isFalse);
  });

  testWidgets('dynamic constraint changes update geometry', (tester) async {
    await tester.pumpWidget(
      _viewport(
        controller: scroll,
        slivers: <Widget>[sliver(extent: 400), _box(2000)],
      ),
    );
    expect(recorder.value!.geometry.paintExtent, 400);

    scroll.jumpTo(150);
    await tester.pump();
    expect(recorder.value!.constraints.scrollOffset, 150);
    expect(recorder.value!.geometry.paintExtent, 250);
    expect(recorder.value!.geometry.layoutExtent, 250);
    expect(recorder.value!.geometry.maxPaintExtent, 400);
  });

  testWidgets('pinned mode separates paintExtent from layoutExtent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(
        controller: scroll,
        slivers: <Widget>[
          sliver(extent: 80, mode: ProtocolLayoutMode.pinned),
          _box(3000),
        ],
      ),
    );
    expect(recorder.value!.geometry.paintExtent, 80);
    expect(recorder.value!.geometry.layoutExtent, 80);

    scroll.jumpTo(200);
    await tester.pump();
    expect(recorder.value!.geometry.paintExtent, 80);
    expect(recorder.value!.geometry.layoutExtent, 0);
    expect(recorder.value!.geometry.maxScrollObstructionExtent, 80);
  });

  testWidgets('layoutExtent of a flowing sliver displaces the next sliver', (
    tester,
  ) async {
    const Key next = Key('next');
    await tester.pumpWidget(
      _viewport(
        controller: scroll,
        slivers: <Widget>[
          sliver(extent: 200),
          const SliverToBoxAdapter(child: SizedBox(key: next, height: 80)),
          _box(2000),
        ],
      ),
    );

    expect(tester.getTopLeft(find.byKey(next)).dy, 200);

    scroll.jumpTo(50);
    await tester.pump();
    expect(recorder.value!.geometry.layoutExtent, 150);
    expect(tester.getTopLeft(find.byKey(next)).dy, 150);
  });

  testWidgets('hit tests the painted region', (tester) async {
    await tester.pumpWidget(_viewport(slivers: <Widget>[sliver(extent: 200)]));

    final RenderProtocolSliver render = tester.renderObject(
      find.byType(ProtocolSliver),
    );
    final SliverHitTestResult result = SliverHitTestResult();
    expect(
      render.hitTest(result, mainAxisPosition: 40, crossAxisPosition: 40),
      isTrue,
    );
    expect(
      render.hitTest(
        SliverHitTestResult(),
        mainAxisPosition: 240,
        crossAxisPosition: 40,
      ),
      isFalse,
    );
  });

  testWidgets('viewport resize changes crossAxisExtent and remaining paint', (
    tester,
  ) async {
    await tester.pumpWidget(
      _viewport(slivers: <Widget>[_box(100), sliver(extent: 200)]),
    );
    expect(recorder.value!.constraints.crossAxisExtent, 800);
    expect(recorder.value!.constraints.viewportMainAxisExtent, 600);

    tester.view.physicalSize = const Size(400, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pump();

    expect(recorder.value!.constraints.crossAxisExtent, 400);
    expect(recorder.value!.constraints.viewportMainAxisExtent, 500);
    expect(recorder.value!.constraints.remainingPaintExtent, 400);
  });
}
