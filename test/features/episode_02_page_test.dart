import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/features/episodes/episode_02/episode_02_page.dart';
import 'package:sliverskit/features/episodes/episode_02/presentation/widgets/lab_viewport.dart';
import 'package:sliverskit/features/episodes/episode_02/rendering/render_sliver/protocol_sliver.dart';
import 'package:sliverskit/features/episodes/episode_page.dart';
import 'package:sliverskit/shared/models/episode_catalog.dart';

import '../support/pump.dart';

Finder get _labScrollView => find.byKey(LabViewport.viewportKey);

void main() {
  testWidgets('the episode page launches the registered demo', (tester) async {
    setSurfaceSize(tester, const Size(800, 3000));
    await pumpPage(tester, EpisodePage(episode: EpisodeCatalog.byNumber(2)!));

    expect(find.text('Not implemented yet'), findsNothing);
    await tester.tap(find.text('Launch demo'));
    await tester.pumpAndSettle();
    expect(find.byType(Episode02Page), findsOneWidget);
  });

  testWidgets('shows the protocol introduction and live inspectors', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(1200, 1600));
    await pumpPage(tester, const Episode02Page());
    await tester.pump();

    expect(find.text('Sliver Constraints & Geometry'), findsOneWidget);
    expect(find.textContaining('Constraints go in'), findsOneWidget);
    expect(find.text('SLIVERCONSTRAINTS · IN'), findsOneWidget);
    expect(find.text('SLIVERGEOMETRY · OUT'), findsOneWidget);
    expect(find.text('scrollOffset'), findsWidgets);
    expect(find.byType(ProtocolSliver), findsOneWidget);
  });

  testWidgets('inspector values follow a real scroll', (tester) async {
    setSurfaceSize(tester, const Size(1200, 1600));
    await pumpPage(tester, const Episode02Page());
    await tester.pump();

    RenderProtocolSliver protocol() =>
        tester.renderObject(find.byType(ProtocolSliver));

    expect(protocol().constraints.scrollOffset, 0);

    await tester.drag(_labScrollView, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(protocol().constraints.scrollOffset, greaterThan(0));
    expect(find.text('scrollOffset'), findsWidgets);
  });

  testWidgets('reset restores the scroll position', (tester) async {
    setSurfaceSize(tester, const Size(1200, 1600));
    await pumpPage(tester, const Episode02Page());
    await tester.pump();

    await tester.drag(_labScrollView, const Offset(0, -240));
    await tester.pumpAndSettle();

    final CustomScrollView view = tester.widget(_labScrollView);
    expect(view.controller!.offset, greaterThan(0));

    await tester.tap(find.byTooltip('Reset scroll position'));
    await tester.pumpAndSettle();
    expect(view.controller!.offset, 0);
  });

  testWidgets('switches between sliver inspectors', (tester) async {
    setSurfaceSize(tester, const Size(1200, 1600));
    await pumpPage(tester, const Episode02Page());
    await tester.pump();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Header'));
    await tester.pumpAndSettle();
    await tester.pump();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Header'))
          .selected,
      isTrue,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Grid'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Grid'))
          .selected,
      isTrue,
    );
  });

  testWidgets('experiment 3 separates paintExtent from layoutExtent', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(1200, 1600));
    await pumpPage(tester, const Episode02Page());
    await tester.pump();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '3 · Layout'));
    await tester.tap(find.widgetWithText(ChoiceChip, '3 · Layout'));
    await tester.pumpAndSettle();
    await tester.pump();

    final RenderProtocolSliver protocol = tester.renderObject(
      find.byType(ProtocolSliver),
    );
    expect(protocol.geometry!.paintExtent, protocol.geometry!.layoutExtent);

    tester.widget<CustomScrollView>(_labScrollView).controller!.jumpTo(120);
    await tester.pump();
    await tester.pump();

    expect(protocol.geometry!.paintExtent, greaterThan(0));
    expect(protocol.geometry!.layoutExtent, 0);
    expect(
      protocol.geometry!.paintExtent,
      greaterThan(protocol.geometry!.layoutExtent),
    );
  });

  testWidgets('experiment 2 reduces remainingPaintExtent as preceding grows', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(1200, 1600));
    await pumpPage(tester, const Episode02Page());
    await tester.pump();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '2 · Paint'));
    await tester.tap(find.widgetWithText(ChoiceChip, '2 · Paint'));
    await tester.pumpAndSettle();
    await tester.pump();

    final RenderProtocolSliver protocol = tester.renderObject(
      find.byType(ProtocolSliver),
    );
    final double before = protocol.constraints.remainingPaintExtent;

    final Slider slider = tester.widget(find.byType(Slider));
    slider.onChanged!(LabPreceding.max);
    await tester.pumpAndSettle();
    await tester.pump();

    expect(protocol.constraints.remainingPaintExtent, lessThan(before));
  });

  for (final Size size in <Size>[
    const Size(320, 568),
    const Size(390, 844),
    const Size(1440, 900),
  ]) {
    testWidgets('lays out without overflow at ${size.width.round()} px', (
      tester,
    ) async {
      setSurfaceSize(tester, size);
      await pumpPage(tester, const Episode02Page());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}

/// Local alias so the test does not import LabConfig just for one number.
abstract final class LabPreceding {
  static const double max = 520;
}
