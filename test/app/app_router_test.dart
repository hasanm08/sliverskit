import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/app/app.dart';
import 'package:sliverskit/app/router/app_router.dart';
import 'package:sliverskit/features/architecture/architecture_page.dart';
import 'package:sliverskit/features/episodes/episode_page.dart';
import 'package:sliverskit/features/home/home_page.dart';
import 'package:sliverskit/playground/sliver_inspector/sliver_inspector_page.dart';

void main() {
  group('AppRouter.episodeNumberOf', () {
    test('round-trips with AppRouter.episode', () {
      expect(AppRouter.episodeNumberOf(AppRouter.episode(4)), 4);
    });

    test('rejects malformed names', () {
      expect(AppRouter.episodeNumberOf(null), isNull);
      expect(AppRouter.episodeNumberOf('/'), isNull);
      expect(AppRouter.episodeNumberOf('/episode/'), isNull);
      expect(AppRouter.episodeNumberOf('/episode/abc'), isNull);
      expect(AppRouter.episodeNumberOf('/episodes/3'), isNull);
    });
  });

  testWidgets('the app starts on the dark-themed home page', (tester) async {
    await tester.pumpWidget(const SliversKitApp());
    expect(find.byType(HomePage), findsOneWidget);
    final BuildContext context = tester.element(find.byType(HomePage));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).useMaterial3, isTrue);
  });

  Future<void> open(WidgetTester tester, String route) async {
    await tester.pumpWidget(const SliversKitApp());
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pushNamed(route);
    await tester.pumpAndSettle();
  }

  testWidgets('routes to the playground', (tester) async {
    await open(tester, AppRouter.playground);
    expect(find.byType(SliverInspectorPage), findsOneWidget);
  });

  testWidgets('routes to the architecture explorer', (tester) async {
    await open(tester, AppRouter.architecture);
    expect(find.byType(ArchitecturePage), findsOneWidget);
  });

  testWidgets('routes to an episode by number', (tester) async {
    await open(tester, AppRouter.episode(6));
    final EpisodePage page = tester.widget(find.byType(EpisodePage));
    expect(page.episode.number, 6);
  });

  testWidgets('shows a not-found page for unknown routes and episodes', (
    tester,
  ) async {
    await open(tester, '/episode/42');
    expect(find.text('Not found'), findsOneWidget);
    expect(find.byType(EpisodePage), findsNothing);
  });
}
