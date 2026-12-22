import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/core/constants/app_info.dart';
import 'package:sliverskit/features/architecture/architecture_page.dart';
import 'package:sliverskit/features/episodes/episode_page.dart';
import 'package:sliverskit/features/home/home_page.dart';
import 'package:sliverskit/features/home/widgets/episode_tile.dart';
import 'package:sliverskit/features/home/widgets/featured_strip.dart';
import 'package:sliverskit/features/home/widgets/progress_overview.dart';
import 'package:sliverskit/playground/sliver_inspector/sliver_inspector_page.dart';

import '../support/pump.dart';

Finder get _catalogScrollable => find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  testWidgets('shows branding, progress and featured demonstrations', (
    tester,
  ) async {
    // Tall surface: finders skip slivers that are below the fold.
    setSurfaceSize(tester, const Size(800, 2400));
    await pumpPage(tester, const HomePage());

    expect(find.text(AppInfo.name), findsOneWidget);
    expect(find.text(AppInfo.tagline), findsOneWidget);
    expect(find.byType(ProgressOverview), findsOneWidget);
    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.byType(FeaturedStrip), findsOneWidget);
    expect(find.text('Sliver Inspector'), findsOneWidget);
  });

  testWidgets('builds episode tiles lazily', (tester) async {
    await pumpPage(tester, const HomePage());

    // Ten episodes exist, but tiles far below the 600 px viewport and its
    // cache region must not have been built yet.
    expect(find.text('Scroll-Driven Animations'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Scroll-Driven Animations'),
      300,
      scrollable: _catalogScrollable,
    );
    expect(find.text('Scroll-Driven Animations'), findsOneWidget);
  });

  testWidgets('keeps the app bar and search field pinned while scrolling', (
    tester,
  ) async {
    await pumpPage(tester, const HomePage());

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();

    expect(find.text(AppInfo.name), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    final Rect appBar = tester.getRect(find.byType(AppBar));
    final Rect search = tester.getRect(find.byType(TextField));
    expect(appBar.top, 0);
    expect(
      search.top,
      greaterThanOrEqualTo(appBar.bottom),
      reason: 'the search header pins below the app bar, not under it',
    );
    expect(search.bottom, lessThan(200));
    // The hero has scrolled away.
    expect(find.text(AppInfo.tagline), findsNothing);
  });

  testWidgets('search filters the catalog and reports the result count', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(800, 2400));
    await pumpPage(tester, const HomePage());
    expect(find.byType(EpisodeTile), findsNWidgets(10));
    expect(find.text('10 results'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'masonry');
    await tester.pump();

    expect(find.byType(EpisodeTile), findsOneWidget);
    expect(find.text('Masonry Feed'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
  });

  testWidgets('search shows an empty state and can be cleared', (tester) async {
    setSurfaceSize(tester, const Size(800, 2400));
    await pumpPage(tester, const HomePage());

    await tester.enterText(find.byType(TextField), 'qwertyuiop');
    await tester.pump();
    expect(find.byType(EpisodeTile), findsNothing);
    expect(find.text('No episodes match "qwertyuiop"'), findsOneWidget);
    expect(find.text('0 results'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.byType(EpisodeTile), findsNWidgets(10));
    expect(find.byTooltip('Clear search'), findsNothing);
  });

  testWidgets('tapping an episode opens its explorer page', (tester) async {
    setSurfaceSize(tester, const Size(800, 2400));
    await pumpPage(tester, const HomePage());

    await tester.tap(find.text('Constraints & Geometry'));
    await tester.pumpAndSettle();

    final EpisodePage page = tester.widget(find.byType(EpisodePage));
    expect(page.episode.number, 2);
  });

  testWidgets('app bar actions open the playground and architecture pages', (
    tester,
  ) async {
    await pumpPage(tester, const HomePage());

    await tester.tap(find.byTooltip('Sliver Inspector'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverInspectorPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Architecture Explorer'));
    await tester.pumpAndSettle();
    expect(find.byType(ArchitecturePage), findsOneWidget);
  });

  for (final Size size in <Size>[
    const Size(320, 568),
    const Size(390, 844),
    const Size(1440, 900),
  ]) {
    testWidgets('lays out without overflow at ${size.width.round()} px wide', (
      tester,
    ) async {
      setSurfaceSize(tester, size);
      await pumpPage(tester, const HomePage());
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
