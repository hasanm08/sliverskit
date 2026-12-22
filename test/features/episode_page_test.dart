import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/features/episodes/episode_demos.dart';
import 'package:sliverskit/features/episodes/episode_page.dart';
import 'package:sliverskit/playground/sliver_inspector/sliver_inspector_page.dart';
import 'package:sliverskit/shared/models/episode.dart';
import 'package:sliverskit/shared/models/episode_catalog.dart';

import '../support/pump.dart';

void main() {
  final Episode episode = EpisodeCatalog.byNumber(2)!;

  // A tall surface keeps every section on stage for the finders.
  const Size tall = Size(800, 3000);

  testWidgets('shows the episode metadata, objectives and architecture', (
    tester,
  ) async {
    setSurfaceSize(tester, tall);
    await pumpPage(tester, EpisodePage(episode: episode));

    expect(find.text('Episode 02'), findsOneWidget);
    expect(find.text(episode.title), findsOneWidget);
    expect(find.text(episode.description), findsOneWidget);
    expect(find.text(episode.difficulty.label), findsOneWidget);
    expect(find.text('Phase ${episode.phase}'), findsOneWidget);
    for (final String objective in episode.objectives) {
      expect(find.text(objective), findsOneWidget);
    }
    for (final ArchitectureNote note in episode.architectureNotes) {
      expect(find.text(note.heading), findsOneWidget);
      expect(find.text(note.body), findsOneWidget);
    }
    expect(find.text(episode.sourcePath), findsOneWidget);
    expect(find.text(episode.docsPath), findsOneWidget);
  });

  testWidgets('states plainly when an episode has no demo yet', (tester) async {
    setSurfaceSize(tester, tall);
    expect(
      EpisodeDemos.of(episode.number),
      isNull,
      reason: 'update this test when episode 2 is implemented',
    );
    await pumpPage(tester, EpisodePage(episode: episode));

    expect(find.text('Not implemented yet'), findsOneWidget);
    expect(find.text('Launch demo'), findsNothing);

    await tester.tap(find.text('Open Sliver Inspector'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverInspectorPage), findsOneWidget);
  });

  testWidgets('launches a registered demo', (tester) async {
    setSurfaceSize(tester, tall);
    await pumpPage(
      tester,
      EpisodePage(
        episode: episode,
        demoBuilder: (context) =>
            const Scaffold(body: Center(child: Text('demo running'))),
      ),
    );

    expect(find.text('Not implemented yet'), findsNothing);
    await tester.tap(find.text('Launch demo'));
    await tester.pumpAndSettle();
    expect(find.text('demo running'), findsOneWidget);
  });

  testWidgets('navigates to the next and previous episodes', (tester) async {
    setSurfaceSize(tester, tall);
    await pumpPage(tester, EpisodePage(episode: episode));

    await tester.tap(find.text('Episode 03'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EpisodePage>(find.byType(EpisodePage)).episode.number,
      3,
    );

    await tester.tap(find.text('Episode 02'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EpisodePage>(find.byType(EpisodePage)).episode.number,
      2,
    );
  });

  testWidgets('first and last episodes omit the missing neighbor', (
    tester,
  ) async {
    setSurfaceSize(tester, tall);
    await pumpPage(tester, EpisodePage(episode: EpisodeCatalog.byNumber(1)!));
    expect(find.text('Episode 02'), findsOneWidget);
    expect(find.text('Episode 00'), findsNothing);

    await pumpPage(tester, EpisodePage(episode: EpisodeCatalog.byNumber(10)!));
    await tester.pumpAndSettle();
    expect(find.text('Episode 09'), findsOneWidget);
    expect(find.text('Episode 11'), findsNothing);
  });

  testWidgets('copies the source path to the clipboard', (tester) async {
    setSurfaceSize(tester, tall);
    final List<MethodCall> calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpPage(tester, EpisodePage(episode: episode));

    await tester.tap(find.byTooltip('Copy Code'));
    await tester.pump();

    final MethodCall copy = calls.singleWhere(
      (call) => call.method == 'Clipboard.setData',
    );
    expect(
      (copy.arguments as Map<Object?, Object?>)['text'],
      episode.sourcePath,
    );
    expect(find.text('Copied ${episode.sourcePath}'), findsOneWidget);
  });

  for (final int number in <int>[1, 6, 10]) {
    testWidgets('episode $number lays out on a small phone', (tester) async {
      setSurfaceSize(tester, const Size(320, 568));
      await pumpPage(
        tester,
        EpisodePage(episode: EpisodeCatalog.byNumber(number)!),
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
