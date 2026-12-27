import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/features/episodes/episode_03/episode_03_page.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/activity_overview_section.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/category_filter_header.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/collection_card.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/discovery_app_bar.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/featured_hero.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/pinned_tab_bar.dart';
import 'package:sliverskit/features/episodes/episode_03/presentation/widgets/weekly_goal_card.dart';
import 'package:sliverskit/features/episodes/episode_page.dart';
import 'package:sliverskit/shared/models/episode_catalog.dart';

import '../support/pump.dart';

void main() {
  const Size phone = Size(390, 844);
  const double statusBar = 59;

  /// Pumps the page on a device with a status bar and a home indicator.
  Future<void> pumpEpisode(
    WidgetTester tester, {
    Size size = phone,
    double textScale = 1,
  }) async {
    setSurfaceSize(tester, size);
    tester.view.padding = const FakeViewPadding(top: statusBar, bottom: 34);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpPage(tester, const Episode03Page());
  }

  Future<void> scroll(WidgetTester tester, double dy) async {
    // Start low on the left edge, clear of the horizontal strips' snap.
    await tester.dragFrom(
      Offset(8, tester.view.physicalSize.height * 0.7),
      Offset(0, dy),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(Tab, label));
    await tester.pumpAndSettle();
  }

  double appBarExtent(WidgetTester tester) => tester
      .renderObject<RenderSliver>(find.byType(SliverAppBar))
      .geometry!
      .paintExtent;

  double tabsBottom(WidgetTester tester) =>
      tester.getRect(find.byType(PinnedTabBar)).bottom;

  double innerOffset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.descendant(
                of: find.byType(TabBarView),
                matching: find.byType(CustomScrollView),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;

  testWidgets('the episode page launches the registered demo', (tester) async {
    setSurfaceSize(tester, const Size(800, 2400));
    await pumpPage(tester, EpisodePage(episode: EpisodeCatalog.byNumber(3)!));

    expect(find.text('Not implemented yet'), findsNothing);
    await tester.tap(find.text('Launch demo'));
    await tester.pumpAndSettle();
    expect(find.byType(Episode03Page), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });

  group('overlap', () {
    testWidgets('content starts exactly below the expanded header', (
      tester,
    ) async {
      await pumpEpisode(tester);
      expect(tabsBottom(tester), statusBar + DiscoveryAppBar.expandedHeight);

      // Equality catches both failures: hidden content and a blank gap.
      expect(tester.getRect(find.byType(FeaturedHero)).top, tabsBottom(tester));
      await openTab(tester, 'Discover');
      expect(
        tester.getRect(find.byType(ChoiceChip).first).top,
        greaterThanOrEqualTo(tabsBottom(tester)),
      );
      await openTab(tester, 'Activity');
      expect(
        tester.getRect(find.byType(WeeklyGoalCard)).top,
        tabsBottom(tester) + 20,
      );
    });

    testWidgets('content stays attached at every point of the collapse', (
      tester,
    ) async {
      await pumpEpisode(tester);
      final TestGesture gesture = await tester.startGesture(
        const Offset(8, 700),
      );
      const double range =
          DiscoveryAppBar.expandedHeight - DiscoveryAppBar.collapsedHeight;
      for (double moved = 0; moved < range; moved += 11) {
        await gesture.moveBy(const Offset(0, -11));
        await tester.pump();
        if (innerOffset(tester) == 0) {
          expect(
            tester.getRect(find.byType(FeaturedHero)).top,
            moreOrLessEquals(tabsBottom(tester), epsilon: 0.01),
          );
        }
      }
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a tab opened after a collapse starts below the tabs', (
      tester,
    ) async {
      await pumpEpisode(tester);
      await scroll(tester, -600);
      expect(appBarExtent(tester), statusBar + DiscoveryAppBar.collapsedHeight);
      expect(innerOffset(tester), greaterThan(0));

      await openTab(tester, 'Activity');
      expect(innerOffset(tester), 0);
      expect(
        tester.getRect(find.byType(WeeklyGoalCard)).top,
        tabsBottom(tester) + 20,
      );
    });

    testWidgets('the Discover filter pins directly below the tabs', (
      tester,
    ) async {
      await pumpEpisode(tester);
      await openTab(tester, 'Discover');
      await scroll(tester, -600);

      final Finder filter = find.ancestor(
        of: find.byType(ChoiceChip).first,
        matching: find.byType(ColoredBox),
      );
      final Rect rect = tester.getRect(filter.first);
      expect(rect.top, tabsBottom(tester));
      expect(rect.height, CategoryFilterHeader.height);
    });

    // Documents why the hero and the tabs are not separate header slivers.
    testWidgets('a second pinned header is not covered by one absorber', (
      tester,
    ) async {
      setSurfaceSize(tester, phone);
      const Key first = Key('first');
      await pumpPage(
        tester,
        Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (BuildContext context, _) => <Widget>[
              const SliverAppBar(pinned: true, expandedHeight: 200),
              const SliverToBoxAdapter(child: SizedBox(height: 300)),
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: const PinnedHeaderSliver(
                  child: SizedBox(key: Key('tabs'), height: 48),
                ),
              ),
            ],
            body: Builder(
              builder: (BuildContext context) => CustomScrollView(
                slivers: <Widget>[
                  SliverOverlapInjector(
                    handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                      context,
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(key: first, height: 2000),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final ScrollableState outer = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      outer.position.jumpTo(outer.position.maxScrollExtent);
      await tester.pump();

      final double hidden =
          tester.getRect(find.byKey(const Key('tabs'))).bottom -
          tester.getRect(find.byKey(first)).top;
      expect(hidden, kToolbarHeight);
    });
  });

  group('scrolling', () {
    testWidgets('scrolling back expands the header again', (tester) async {
      await pumpEpisode(tester);
      await scroll(tester, -600);
      expect(appBarExtent(tester), statusBar + DiscoveryAppBar.collapsedHeight);
      await scroll(tester, 560);
      await scroll(tester, 560);
      expect(appBarExtent(tester), statusBar + DiscoveryAppBar.expandedHeight);
      expect(innerOffset(tester), 0);
    });

    testWidgets('each tab keeps its own offset', (tester) async {
      await pumpEpisode(tester);
      await scroll(tester, -500);
      final double overview = innerOffset(tester);
      expect(overview, greaterThan(0));

      await openTab(tester, 'Discover');
      expect(innerOffset(tester), 0);
      await scroll(tester, -200);
      final double discover = innerOffset(tester);
      expect(discover, greaterThan(0));

      await openTab(tester, 'Overview');
      expect(innerOffset(tester), overview);
      await openTab(tester, 'Discover');
      expect(innerOffset(tester), discover);
    });

    testWidgets('horizontal strips do not restore the vertical offset', (
      tester,
    ) async {
      await pumpEpisode(tester);
      await scroll(tester, -500);
      await openTab(tester, 'Activity');
      await openTab(tester, 'Overview');

      final ScrollableState strip = tester.state<ScrollableState>(
        find
            .ancestor(
              of: find.byType(CollectionCard).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(strip.position.axis, Axis.horizontal);
      expect(strip.position.pixels, 0);
      expect(innerOffset(tester), greaterThan(0));
    });

    testWidgets('the last Overview section clears the home indicator', (
      tester,
    ) async {
      await pumpEpisode(tester);
      for (int i = 0; i < 6; i++) {
        await scroll(tester, -560);
      }
      final Rect last = tester.getRect(find.byType(ActivityOverviewSection));
      expect(last.bottom, lessThanOrEqualTo(phone.height - 34));
      expect(last.bottom, greaterThan(phone.height - 34 - 60));
    });
  });

  group('interaction', () {
    testWidgets('the hero opens its details', (tester) async {
      await pumpEpisode(tester);
      await tester.tap(find.text('Open the route'));
      await tester.pumpAndSettle();
      expect(find.text('Coastal light, after hours'), findsOneWidget);
    });

    testWidgets('filters places, survives a tab switch and handles empty', (
      tester,
    ) async {
      await pumpEpisode(tester);
      await openTab(tester, 'Discover');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Dining'));
      await tester.pumpAndSettle();
      expect(find.text('Amber Counter'), findsOneWidget);
      expect(find.text('Ferry House'), findsNothing);

      await openTab(tester, 'Activity');
      await openTab(tester, 'Discover');
      expect(find.text('Ferry House'), findsNothing);

      final Finder wellness = find.widgetWithText(ChoiceChip, 'Wellness');
      await tester.scrollUntilVisible(
        wellness,
        80,
        scrollable: find
            .ancestor(
              of: find.byType(ChoiceChip).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(wellness);
      await tester.pumpAndSettle();
      await tester.tap(wellness);
      await tester.pumpAndSettle();
      expect(find.text('No Wellness places yet'), findsOneWidget);
    });

    testWidgets('search opens a result and reports no matches', (tester) async {
      await pumpEpisode(tester);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matches'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'signal');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Signal Roof'));
      await tester.pumpAndSettle();
      expect(
        find.text('The city grid, seen from the old mast.'),
        findsOneWidget,
      );
    });

    testWidgets('notifications open', (tester) async {
      await pumpEpisode(tester);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Late opening'), findsOneWidget);
    });
  });

  // Any overflow or layout exception fails these tests.
  for (final (Size size, double textScale) in <(Size, double)>[
    (const Size(320, 568), 1),
    (const Size(320, 568), 2),
    (const Size(390, 844), 1.5),
    (const Size(844, 390), 1),
    (const Size(1024, 1366), 1),
    (const Size(1440, 900), 1),
  ]) {
    testWidgets('lays out at ${size.width.round()}x${size.height.round()}, '
        'text x$textScale', (tester) async {
      await pumpEpisode(tester, size: size, textScale: textScale);
      for (final String tab in <String>['Overview', 'Discover', 'Activity']) {
        await openTab(tester, tab);
        for (int i = 0; i < 8; i++) {
          await scroll(tester, -size.height * 0.6);
        }
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  }
}
