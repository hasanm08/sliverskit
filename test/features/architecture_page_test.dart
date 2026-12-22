import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/features/architecture/architecture_content.dart';
import 'package:sliverskit/features/architecture/architecture_page.dart';
import 'package:sliverskit/playground/sliver_inspector/sliver_inspector_page.dart';
import 'package:sliverskit/shared/visualizations/viewport_schematic_diagram.dart';

import '../support/pump.dart';

void main() {
  const Size tall = Size(900, 6000);

  testWidgets('presents every pipeline stage and protocol field', (
    tester,
  ) async {
    setSurfaceSize(tester, tall);
    await pumpPage(tester, const ArchitecturePage());

    for (final PipelineStage stage in ArchitectureContent.pipeline) {
      expect(find.text(stage.name), findsOneWidget);
    }
    for (final ProtocolField field in <ProtocolField>[
      ...ArchitectureContent.constraints,
      ...ArchitectureContent.geometry,
    ]) {
      expect(find.text(field.name), findsWidgets);
      expect(find.text(field.meaning), findsOneWidget);
    }
    for (final String step in <String>[
      ...ArchitectureContent.layoutAndPaintFlow,
      ...ArchitectureContent.childLifecycle,
    ]) {
      expect(find.text(step), findsOneWidget);
    }
  });

  testWidgets('the schematic table follows the scroll offset slider', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ViewportSchematicDiagram()),
        ),
      ),
    );

    // Offset 0: window [0, 480] shows Header, Intro and the start of List.
    // Grid starts at 1260, beyond the cache region that ends at 730.
    expect(find.text('visible'), findsNWidgets(3));
    expect(find.text('off-screen'), findsNWidgets(2));
    expect(find.text('cache region'), findsNothing);

    // Drag the slider to its end: only the tail of the content is visible.
    final Rect slider = tester.getRect(find.byType(Slider));
    await tester.dragFrom(
      slider.centerLeft + const Offset(4, 0),
      Offset(slider.width, 0),
    );
    await tester.pump();

    // Content is 1940 px, viewport 480 px, so the max offset is 1460:
    // window [1460, 1940] shows the end of Grid and all of Footer, and the
    // leading cache region [1210, 1460] reaches the end of List.
    expect(find.text('1460'), findsWidgets);
    expect(find.text('visible'), findsNWidgets(2));
    expect(find.text('off-screen'), findsNWidgets(2));
    expect(find.text('cache region'), findsOneWidget);
  });

  testWidgets('links to the live inspector', (tester) async {
    setSurfaceSize(tester, tall);
    await pumpPage(tester, const ArchitecturePage());

    await tester.tap(find.text('Inspect a live viewport'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverInspectorPage), findsOneWidget);
  });

  testWidgets('lays out on a small phone', (tester) async {
    setSurfaceSize(tester, const Size(320, 568));
    await pumpPage(tester, const ArchitecturePage());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
