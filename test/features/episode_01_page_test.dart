import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/features/episodes/episode_01/app_bar_demo.dart';
import 'package:sliverskit/features/episodes/episode_01/episode_01_page.dart';
import 'package:sliverskit/features/episodes/episode_01/sliver_grid_demo.dart';
import 'package:sliverskit/features/episodes/episode_01/sliver_list_demo.dart';
import 'package:sliverskit/features/episodes/episode_page.dart';
import 'package:sliverskit/shared/models/episode_catalog.dart';

import '../support/pump.dart';

void main() {
  const Size phone = Size(400, 800);

  double appBarPaintExtent(WidgetTester tester) => tester
      // A sliver that paints nothing is offstage for finders.
      .renderObject<RenderSliver>(
        find.byType(SliverAppBar, skipOffstage: false),
      )
      .geometry!
      .paintExtent;

  Future<void> scroll(WidgetTester tester, double dy) async {
    await tester.drag(find.byType(CustomScrollView), Offset(0, dy));
    await tester.pumpAndSettle();
  }

  Future<void> toggle(WidgetTester tester, String chip) async {
    await tester.tap(find.widgetWithText(FilterChip, chip));
    await tester.pumpAndSettle();
  }

  testWidgets('the episode page launches the registered demo', (tester) async {
    setSurfaceSize(tester, const Size(800, 3000));
    await pumpPage(tester, EpisodePage(episode: EpisodeCatalog.byNumber(1)!));

    expect(find.text('Not implemented yet'), findsNothing);
    await tester.tap(find.text('Launch demo'));
    await tester.pumpAndSettle();
    expect(find.byType(Episode01Page), findsOneWidget);
    expect(find.byType(AppBarDemo), findsOneWidget);
  });

  group('app bar', () {
    testWidgets('starts expanded and pinned', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(tester, const Episode01Page());
      expect(appBarPaintExtent(tester), AppBarDemo.expandedHeight);

      await scroll(tester, -500);
      expect(appBarPaintExtent(tester), kToolbarHeight);
    });

    testWidgets('scrolls away when neither pinned nor floating', (
      tester,
    ) async {
      setSurfaceSize(tester, phone);
      await pumpPage(tester, const Episode01Page());
      await toggle(tester, 'Pinned');

      await scroll(tester, -500);
      expect(appBarPaintExtent(tester), 0);
      await scroll(tester, 60);
      expect(appBarPaintExtent(tester), 0);
    });

    testWidgets('floating returns on reverse scroll', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(tester, const Episode01Page());
      await toggle(tester, 'Pinned');
      await toggle(tester, 'Floating');

      await scroll(tester, -500);
      expect(appBarPaintExtent(tester), 0);

      // A floating header reads the scroll direction during layout, so the
      // frame has to be pumped while the finger is still down.
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(CustomScrollView)),
      );
      await gesture.moveBy(const Offset(0, 30));
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(
        appBarPaintExtent(tester),
        inExclusiveRange(0, AppBarDemo.expandedHeight),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('snap opens the bar fully after a small reverse scroll', (
      tester,
    ) async {
      setSurfaceSize(tester, phone);
      await pumpPage(tester, const Episode01Page());
      await toggle(tester, 'Pinned');
      await toggle(tester, 'Floating');
      await toggle(tester, 'Snap');

      await scroll(tester, -500);
      await scroll(tester, 60);
      expect(appBarPaintExtent(tester), AppBarDemo.expandedHeight);
    });

    testWidgets('snap is unavailable without floating', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(tester, const Episode01Page());
      FilterChip snap() =>
          tester.widget(find.widgetWithText(FilterChip, 'Snap'));

      expect(snap().onSelected, isNull);
      await toggle(tester, 'Floating');
      await toggle(tester, 'Snap');
      expect(snap().selected, isTrue);

      await toggle(tester, 'Floating');
      expect(snap().selected, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stretch grows the bar on overscroll', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(tester, const Episode01Page());
      await toggle(tester, 'Stretch');

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(CustomScrollView)),
      );
      await gesture.moveBy(const Offset(0, 30));
      await gesture.moveBy(const Offset(0, 150));
      await tester.pump();
      expect(appBarPaintExtent(tester), greaterThan(AppBarDemo.expandedHeight));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(appBarPaintExtent(tester), AppBarDemo.expandedHeight);
    });
  });

  group('list', () {
    int builtCount(WidgetTester tester) {
      final Text label = tester.widget(find.textContaining('items built'));
      return int.parse(label.data!.split(' ').first);
    }

    for (final ListVariant variant in ListVariant.values) {
      testWidgets('${variant.sliverType} builds only nearby items', (
        tester,
      ) async {
        setSurfaceSize(tester, phone);
        await pumpPage(
          tester,
          const Episode01Page(initialDemo: Episode01Demo.list),
        );
        await tester.tap(find.widgetWithText(ChoiceChip, variant.label));
        await tester.pumpAndSettle();

        expect(find.text('Item 0'), findsOneWidget);
        expect(builtCount(tester), inInclusiveRange(5, 40));

        await scroll(tester, -2000);
        expect(find.text('Item 0'), findsNothing);
        expect(builtCount(tester), inInclusiveRange(5, 40));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('fixed extent rows share one height', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        const Episode01Page(initialDemo: Episode01Demo.list),
      );
      double gap() =>
          tester.getTopLeft(find.text('Item 2')).dy -
          tester.getTopLeft(find.text('Item 1')).dy;

      final double variable = gap();
      await tester.tap(find.widgetWithText(ChoiceChip, 'fixed extent'));
      await tester.pumpAndSettle();
      expect(gap(), SliverListDemo.fixedItemExtent);
      expect(variable, isNot(SliverListDemo.fixedItemExtent));
    });
  });

  group('grid', () {
    int columns(WidgetTester tester) {
      final double firstRow = tester.getTopLeft(find.text('Tile 0')).dy;
      int count = 0;
      while (find.text('Tile $count').evaluate().isNotEmpty &&
          tester.getTopLeft(find.text('Tile $count')).dy == firstRow) {
        count++;
      }
      return count;
    }

    testWidgets('fixed count follows the column slider', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        const Episode01Page(initialDemo: Episode01Demo.grid),
      );
      expect(columns(tester), 3);

      final Slider slider = tester.widget(find.byType(Slider));
      slider.onChanged!(5);
      await tester.pumpAndSettle();
      expect(find.text('Columns: 5'), findsOneWidget);
      expect(columns(tester), 5);
    });

    testWidgets('max extent derives the columns from the width', (
      tester,
    ) async {
      setSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        const Episode01Page(initialDemo: Episode01Demo.grid),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Max extent'));
      await tester.pumpAndSettle();

      // 400 wide minus 24 padding = 376 available; ceil(376 / (140 + 8)).
      expect(columns(tester), 3);
      final Slider slider = tester.widget(find.byType(Slider));
      slider.onChanged!(80);
      await tester.pumpAndSettle();
      expect(columns(tester), 5);
    });

    testWidgets('builds only nearby tiles', (tester) async {
      setSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        const Episode01Page(initialDemo: Episode01Demo.grid),
      );
      // The count is published one frame after the tiles are built.
      await tester.pumpAndSettle();
      final Text label = tester.widget(find.textContaining('tiles built'));
      final int built = int.parse(label.data!.split(' ').first);
      expect(built, inInclusiveRange(6, 60));
      expect(built, lessThan(SliverGridDemo.tileCount));
    });
  });

  for (final Episode01Demo demo in Episode01Demo.values) {
    testWidgets('${demo.label} demo lays out on a small phone', (tester) async {
      setSurfaceSize(tester, const Size(320, 568));
      await pumpPage(tester, Episode01Page(initialDemo: demo));
      await scroll(tester, -300);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('switches between the three demos', (tester) async {
    setSurfaceSize(tester, phone);
    await pumpPage(tester, const Episode01Page());

    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverListDemo), findsOneWidget);

    await tester.tap(find.text('Grid'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverGridDemo), findsOneWidget);

    await tester.tap(find.text('App bar'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBarDemo), findsOneWidget);
  });
}
