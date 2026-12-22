import 'package:material_ui/material_ui.dart';

import 'app_bar_demo.dart';
import 'sliver_grid_demo.dart';
import 'sliver_list_demo.dart';

/// The demonstrations of episode 1.
enum Episode01Demo {
  appBar('App bar', Icons.web_asset_rounded),
  list('List', Icons.view_agenda_outlined),
  grid('Grid', Icons.grid_view_rounded);

  const Episode01Demo(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Episode 1: slivers composed in one CustomScrollView.
///
/// Three demonstrations share the page: SliverAppBar scrolling behaviors,
/// the lazy list slivers, and SliverGrid with its built-in delegates.
class Episode01Page extends StatefulWidget {
  const Episode01Page({super.key, this.initialDemo = Episode01Demo.appBar});

  final Episode01Demo initialDemo;

  @override
  State<Episode01Page> createState() => _Episode01PageState();
}

class _Episode01PageState extends State<Episode01Page> {
  late Episode01Demo _demo = widget.initialDemo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Episode 01 · Understanding Slivers')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<Episode01Demo>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<Episode01Demo>>[
                    for (final Episode01Demo demo in Episode01Demo.values)
                      ButtonSegment<Episode01Demo>(
                        value: demo,
                        icon: Icon(demo.icon, size: 18),
                        label: Text(demo.label),
                      ),
                  ],
                  selected: <Episode01Demo>{_demo},
                  onSelectionChanged: (selection) =>
                      setState(() => _demo = selection.single),
                ),
              ),
            ),
            Expanded(
              child: switch (_demo) {
                Episode01Demo.appBar => const AppBarDemo(),
                Episode01Demo.list => const SliverListDemo(),
                Episode01Demo.grid => const SliverGridDemo(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
