import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/playground/sliver_inspector/demo_viewport.dart';
import 'package:sliverskit/playground/sliver_inspector/inspector_config.dart';
import 'package:sliverskit/playground/sliver_inspector/sliver_inspector_page.dart';
import 'package:sliverskit/shared/slivers/sliver_probe.dart';
import 'package:sliverskit/shared/visualizations/sliver_snapshot_view.dart';

import '../support/pump.dart';

/// The text of the value shown next to [name] in a [ValueRow].
String _valueOf(WidgetTester tester, String name) {
  final ValueRow row = tester.widget<ValueRow>(
    find.byWidgetPredicate(
      (widget) => widget is ValueRow && widget.name == name,
    ),
  );
  return row.value;
}

Finder get _demoScrollView => find.descendant(
  of: find.byType(DemoViewport),
  matching: find.byType(CustomScrollView),
);

ScrollPosition _position(WidgetTester tester) =>
    tester.widget<CustomScrollView>(_demoScrollView).controller!.position;

Future<void> _pumpInspector(WidgetTester tester) async {
  // Wide and tall enough for the side-by-side layout with the whole panel
  // on stage.
  setSurfaceSize(tester, const Size(1200, 1400));
  await pumpPage(tester, const SliverInspectorPage());
  // One more frame: readouts trail layout by a frame.
  await tester.pump();
}

void main() {
  group('InspectorConfig', () {
    test('hides the grid target when the grid is disabled', () {
      expect(const InspectorConfig().availableTargets, ProbeTarget.values);
      expect(
        const InspectorConfig(showGrid: false).availableTargets,
        isNot(contains(ProbeTarget.grid)),
      );
    });

    test('copyWith replaces only the given fields', () {
      final InspectorConfig config = const InspectorConfig().copyWith(
        listItemCount: 3,
      );
      expect(config.listItemCount, 3);
      expect(config.headerMode, HeaderMode.pinned);
      expect(config.showGrid, isTrue);
    });
  });

  testWidgets('shows the header probe and scroll position on first layout', (
    tester,
  ) async {
    await _pumpInspector(tester);

    // Slivers below the fold are off stage for finders, but still mounted.
    expect(find.byType(SliverProbe, skipOffstage: false), findsNWidgets(5));
    expect(_valueOf(tester, 'scrollOffset'), '0.0');
    expect(
      _valueOf(tester, 'paintExtent'),
      DemoViewport.headerExpandedHeight.toStringAsFixed(1),
    );
    expect(_valueOf(tester, 'pixels'), '0.0');
  });

  testWidgets('readouts follow the scroll position', (tester) async {
    await _pumpInspector(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Intro'));
    await tester.pump();
    await tester.pump();
    expect(_valueOf(tester, 'scrollExtent'), '120.0');
    expect(_valueOf(tester, 'paintExtent'), '120.0');

    _position(tester).jumpTo(200);
    await tester.pump();
    await tester.pump();

    // Intro starts after the 140 px header, so it is 60 px past the top.
    expect(_valueOf(tester, 'pixels'), '200.0');
    expect(_valueOf(tester, 'scrollOffset'), '60.0');
    expect(_valueOf(tester, 'precedingScrollExtent'), '140.0');
  });

  testWidgets('a pinned header keeps painting but stops taking layout space', (
    tester,
  ) async {
    await _pumpInspector(tester);

    _position(tester).jumpTo(600);
    await tester.pump();
    await tester.pump();

    expect(_valueOf(tester, 'paintExtent'), kToolbarHeight.toStringAsFixed(1));
    expect(_valueOf(tester, 'layoutExtent'), '0.0');
    expect(_valueOf(tester, 'visible'), 'true');
  });

  testWidgets('a scrolling header leaves the viewport entirely', (
    tester,
  ) async {
    await _pumpInspector(tester);

    await tester.tap(find.text('Scrolls'));
    await tester.pump();
    _position(tester).jumpTo(600);
    await tester.pump();
    await tester.pump();

    expect(_valueOf(tester, 'paintExtent'), '0.0');
    expect(_valueOf(tester, 'visible'), 'false');
  });

  testWidgets('a floating header returns on reverse scroll', (tester) async {
    await _pumpInspector(tester);

    await tester.tap(find.text('Floating'));
    await tester.pump();
    await tester.drag(_demoScrollView, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(_valueOf(tester, 'paintExtent'), '0.0');

    // Drag back in steps with frames in between. A floating header expands
    // only while layout sees ScrollDirection.forward, and a single-step
    // drag has already ended (direction idle) by the time a frame runs.
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(_demoScrollView),
    );
    for (int i = 0; i < 4; i++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(double.parse(_valueOf(tester, 'paintExtent')), greaterThan(0));
    expect(_position(tester).pixels, greaterThan(300));
  });

  testWidgets('changing the item count changes the list scroll extent', (
    tester,
  ) async {
    await _pumpInspector(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'List'));
    await tester.pump();
    await tester.pump();
    expect(
      _valueOf(tester, 'scrollExtent'),
      (20 * DemoViewport.listItemExtent).toStringAsFixed(1),
    );

    // Move the slider to its maximum.
    final Rect slider = tester.getRect(find.byType(Slider));
    await tester.tapAt(slider.centerRight - const Offset(2, 0));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('List items: ${InspectorConfig.maxListItems}'), findsOne);
    expect(
      _valueOf(tester, 'scrollExtent'),
      (InspectorConfig.maxListItems * DemoViewport.listItemExtent)
          .toStringAsFixed(1),
    );
  });

  testWidgets('removing the grid moves the selection off the grid probe', (
    tester,
  ) async {
    await _pumpInspector(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Grid'));
    await tester.pump();
    expect(find.text(ProbeTarget.grid.sliverType), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'Grid'), findsNothing);
    expect(find.byType(SliverProbe, skipOffstage: false), findsNWidgets(4));
    expect(find.text(ProbeTarget.list.sliverType), findsOneWidget);
  });

  testWidgets('scroll-to-end and scroll-to-start buttons move the viewport', (
    tester,
  ) async {
    await _pumpInspector(tester);

    await tester.tap(find.byTooltip('Scroll to end'));
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, _position(tester).maxScrollExtent);
    expect(_valueOf(tester, 'extentAfter'), '0.0');

    await tester.tap(find.byTooltip('Scroll to start'));
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, 0);
  });

  testWidgets('switches physics without losing the scroll position', (
    tester,
  ) async {
    await _pumpInspector(tester);
    _position(tester).jumpTo(300);
    await tester.pump();

    await tester.tap(find.text('Bouncing'));
    await tester.pumpAndSettle();

    final CustomScrollView view = tester.widget(_demoScrollView);
    expect(view.physics, isA<BouncingScrollPhysics>());
    expect(_position(tester).pixels, 300);
  });

  testWidgets('disposes its controllers when the page is removed', (
    tester,
  ) async {
    await _pumpInspector(tester);
    final ScrollController controller = tester
        .widget<CustomScrollView>(_demoScrollView)
        .controller!;
    controller.jumpTo(100);

    // Remove the page while a layout-driven notification is still pending.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(tester.takeException(), isNull);
    // A disposed ChangeNotifier throws when a listener is added.
    expect(() => controller.addListener(() {}), throwsFlutterError);
  });

  for (final Size size in <Size>[const Size(320, 568), const Size(390, 844)]) {
    testWidgets('stacks the panels on a ${size.width.round()} px phone', (
      tester,
    ) async {
      setSurfaceSize(tester, size);
      await pumpPage(tester, const SliverInspectorPage());
      await tester.pump();

      final Rect viewport = tester.getRect(find.byType(DemoViewport));
      final Rect probeLabel = tester.getRect(find.text('PROBE'));
      expect(probeLabel.top, greaterThan(viewport.bottom));
      expect(tester.takeException(), isNull);
    });
  }
}
