import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utilities/format.dart';
import '../../core/widgets/section_label.dart';
import '../slivers/sliver_probe.dart';
import 'viewport_extent_bar.dart';

/// A readout of one [SliverSnapshot]: an extent bar followed by the
/// constraint and geometry values.
class SliverSnapshotView extends StatelessWidget {
  const SliverSnapshotView({super.key, required this.snapshot});

  final SliverSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final SliverConstraints c = snapshot.constraints;
    final SliverGeometry g = snapshot.geometry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ViewportExtentBar(snapshot: snapshot),
        const SizedBox(height: 6),
        const _BarLegend(),
        const SizedBox(height: 16),
        const SectionLabel('Constraints (in)'),
        const SizedBox(height: 6),
        ValueRow('scrollOffset', formatExtent(c.scrollOffset)),
        ValueRow(
          'precedingScrollExtent',
          formatExtent(c.precedingScrollExtent),
        ),
        ValueRow('overlap', formatExtent(c.overlap)),
        ValueRow('remainingPaintExtent', formatExtent(c.remainingPaintExtent)),
        ValueRow('remainingCacheExtent', formatExtent(c.remainingCacheExtent)),
        ValueRow('cacheOrigin', formatExtent(c.cacheOrigin)),
        ValueRow(
          'viewportMainAxisExtent',
          formatExtent(c.viewportMainAxisExtent),
        ),
        ValueRow('crossAxisExtent', formatExtent(c.crossAxisExtent)),
        ValueRow('userScrollDirection', c.userScrollDirection.name),
        const SizedBox(height: 16),
        const SectionLabel('Geometry (out)'),
        const SizedBox(height: 6),
        ValueRow('scrollExtent', formatExtent(g.scrollExtent)),
        ValueRow('paintExtent', formatExtent(g.paintExtent)),
        ValueRow('layoutExtent', formatExtent(g.layoutExtent)),
        ValueRow('maxPaintExtent', formatExtent(g.maxPaintExtent)),
        ValueRow('paintOrigin', formatExtent(g.paintOrigin)),
        ValueRow('hitTestExtent', formatExtent(g.hitTestExtent)),
        ValueRow('cacheExtent', formatExtent(g.cacheExtent)),
        ValueRow('visible', g.visible.toString()),
        ValueRow('hasVisualOverflow', g.hasVisualOverflow.toString()),
      ],
    );
  }
}

/// A `name  value` line set in monospace with the value right-aligned.
class ValueRow extends StatelessWidget {
  const ValueRow(this.name, this.value, {super.key});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTheme.mono(
      Theme.of(context).textTheme.bodySmall,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: MergeSemantics(
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 12),
            Text(value, style: style.copyWith(color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _BarLegend extends StatelessWidget {
  const _BarLegend();

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.textTertiary);
    return ExcludeSemantics(
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text('bar = viewport', style: style),
          _LegendSwatch(
            label: 'paintExtent',
            style: style,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.55),
            ),
          ),
          _LegendSwatch(
            label: 'layoutExtent',
            style: style,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.textPrimary, width: 2),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({
    required this.label,
    required this.decoration,
    required this.style,
  });

  final String label;
  final Decoration decoration;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: 12,
          height: 12,
          child: DecoratedBox(decoration: decoration),
        ),
        const SizedBox(width: 6),
        Text(label, style: style),
      ],
    );
  }
}
