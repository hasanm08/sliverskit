import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/slivers/sliver_probe.dart';
import 'inspector_config.dart';

/// The scroll view under inspection: five slivers, each wrapped in a
/// [SliverProbe].
///
/// The widget does not own [scrollController] or the probe controllers; the
/// page that creates them disposes them.
class DemoViewport extends StatelessWidget {
  const DemoViewport({
    super.key,
    required this.config,
    required this.scrollController,
    required this.probes,
    required this.selected,
  });

  static const double headerExpandedHeight = 140;
  static const double introHeight = 120;
  static const double listItemExtent = 56;
  static const double footerHeight = 100;
  static const int gridTileCount = 12;

  final InspectorConfig config;
  final ScrollController scrollController;
  final Map<ProbeTarget, SliverProbeController> probes;
  final ProbeTarget selected;

  Widget _probe(ProbeTarget target, Widget sliver) {
    return SliverProbe(
      key: ValueKey<ProbeTarget>(target),
      controller: probes[target]!,
      sliver: sliver,
    );
  }

  @override
  Widget build(BuildContext context) {
    final HeaderMode headerMode = config.headerMode;
    return CustomScrollView(
      controller: scrollController,
      physics: config.physicsMode.physics,
      slivers: <Widget>[
        _probe(
          ProbeTarget.header,
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: headerMode == HeaderMode.pinned,
            floating: headerMode == HeaderMode.floating,
            expandedHeight: headerExpandedHeight,
            backgroundColor: AppColors.surfaceRaised,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.all(16),
              title: _SliverName(
                target: ProbeTarget.header,
                selected: selected == ProbeTarget.header,
              ),
            ),
          ),
        ),
        _probe(
          ProbeTarget.intro,
          SliverToBoxAdapter(
            child: _Block(
              height: introHeight,
              target: ProbeTarget.intro,
              selected: selected == ProbeTarget.intro,
            ),
          ),
        ),
        _probe(
          ProbeTarget.list,
          SliverFixedExtentList.builder(
            itemExtent: listItemExtent,
            itemCount: config.listItemCount,
            itemBuilder: (context, index) =>
                _ListRow(index: index, selected: selected == ProbeTarget.list),
          ),
        ),
        if (config.showGrid)
          _probe(
            ProbeTarget.grid,
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverGrid.count(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: <Widget>[
                  for (int i = 0; i < gridTileCount; i++)
                    _GridTile(index: i, selected: selected == ProbeTarget.grid),
                ],
              ),
            ),
          ),
        _probe(
          ProbeTarget.footer,
          SliverToBoxAdapter(
            child: _Block(
              height: footerHeight,
              target: ProbeTarget.footer,
              selected: selected == ProbeTarget.footer,
            ),
          ),
        ),
      ],
    );
  }
}

Color _tint(bool selected) =>
    selected ? AppColors.accent.withValues(alpha: 0.16) : AppColors.surface;

Color _edge(bool selected) =>
    selected ? AppColors.accent.withValues(alpha: 0.6) : AppColors.outline;

class _SliverName extends StatelessWidget {
  const _SliverName({required this.target, required this.selected});

  final ProbeTarget target;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Text(
      target.label,
      style: AppTheme.mono(Theme.of(context).textTheme.bodyMedium).copyWith(
        color: selected ? AppColors.accent : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.height,
    required this.target,
    required this.selected,
  });

  final double height;
  final ProbeTarget target;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _tint(selected),
        border: Border(bottom: BorderSide(color: _edge(selected))),
      ),
      child: _SliverName(target: target, selected: selected),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.index, required this.selected});

  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _tint(selected),
        border: Border(bottom: BorderSide(color: _edge(selected))),
      ),
      child: Text(
        'List item $index',
        style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
            .copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({required this.index, required this.selected});

  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _tint(selected),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(color: _edge(selected)),
      ),
      child: Center(
        child: Text(
          'G$index',
          style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
              .copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
