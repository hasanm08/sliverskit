import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import 'demo_support.dart';

/// A SliverAppBar, a box, a grid and a list in one CustomScrollView, with
/// switches for the app bar's scrolling behavior.
class AppBarDemo extends StatefulWidget {
  const AppBarDemo({super.key});

  static const double expandedHeight = 180;
  static const int gridTileCount = 6;
  static const int listItemCount = 40;

  @override
  State<AppBarDemo> createState() => _AppBarDemoState();
}

class _AppBarDemoState extends State<AppBarDemo> {
  bool _pinned = true;
  bool _floating = false;
  bool _snap = false;
  bool _stretch = false;

  String get _explanation {
    final String base = switch ((_pinned, _floating)) {
      (false, false) =>
        'The app bar scrolls away with the content and only comes back at '
            'the top.',
      (true, false) =>
        'Pinned: the bar collapses to toolbar height and stays there.',
      (false, true) =>
        'Floating: the bar returns as soon as you scroll back, anywhere in '
            'the content.',
      (true, true) =>
        'Pinned + floating: the toolbar stays, and the expanded part '
            'returns as soon as you scroll back.',
    };
    return <String>[
      base,
      if (_snap) 'Snap: it finishes opening or closing when you let go.',
      if (_stretch) 'Stretch: pull down at the top to overscroll the bar.',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        DemoControls(
          children: <Widget>[
            Wrap(
              spacing: 8,
              children: <Widget>[
                FilterChip(
                  label: const Text('Pinned'),
                  selected: _pinned,
                  onSelected: (value) => setState(() => _pinned = value),
                ),
                FilterChip(
                  label: const Text('Floating'),
                  selected: _floating,
                  onSelected: (value) => setState(() {
                    _floating = value;
                    // SliverAppBar asserts that snap implies floating.
                    if (!value) {
                      _snap = false;
                    }
                  }),
                ),
                FilterChip(
                  label: const Text('Snap'),
                  selected: _snap,
                  onSelected: _floating
                      ? (value) => setState(() => _snap = value)
                      : null,
                ),
                FilterChip(
                  label: const Text('Stretch'),
                  selected: _stretch,
                  onSelected: (value) => setState(() => _stretch = value),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(_explanation, style: text.bodySmall),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            // Stretching needs physics that allow overscroll on every
            // platform.
            physics: _stretch
                ? const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  )
                : null,
            slivers: <Widget>[
              SliverAppBar(
                automaticallyImplyLeading: false,
                primary: false,
                pinned: _pinned,
                floating: _floating,
                snap: _snap,
                stretch: _stretch,
                expandedHeight: AppBarDemo.expandedHeight,
                backgroundColor: AppColors.surfaceRaised,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: const FlexibleSpaceBar(
                  title: Text('SliverAppBar'),
                  titlePadding: EdgeInsets.all(16),
                  stretchModes: <StretchMode>[
                    StretchMode.zoomBackground,
                    StretchMode.fadeTitle,
                  ],
                  background: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          AppColors.accentMuted,
                          AppColors.surfaceRaised,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: _SliverHeading('SliverToBoxAdapter · one box child'),
              ),
              const SliverToBoxAdapter(child: _SliverHeading('SliverGrid')),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverGrid.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.6,
                  children: <Widget>[
                    for (int i = 0; i < AppBarDemo.gridTileCount; i++)
                      DemoTile(index: i),
                  ],
                ),
              ),
              const SliverToBoxAdapter(child: _SliverHeading('SliverList')),
              SliverList.builder(
                itemCount: AppBarDemo.listItemCount,
                itemBuilder: (context, index) =>
                    DemoRow(index: index, height: 52),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliverHeading extends StatelessWidget {
  const _SliverHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: AppColors.textTertiary),
      ),
    );
  }
}
