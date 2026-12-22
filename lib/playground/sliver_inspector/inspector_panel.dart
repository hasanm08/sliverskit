import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utilities/format.dart';
import '../../core/widgets/section_label.dart';
import '../../shared/slivers/sliver_probe.dart';
import '../../shared/visualizations/sliver_snapshot_view.dart';
import 'inspector_config.dart';

/// The inspector's side panel: probe selection, the selected probe's
/// readout, the scroll position and the viewport configuration.
class InspectorPanel extends StatelessWidget {
  const InspectorPanel({
    super.key,
    required this.config,
    required this.selected,
    required this.probe,
    required this.scrollMetrics,
    required this.onSelect,
    required this.onConfigChanged,
    required this.onScrollToStart,
    required this.onScrollToEnd,
  });

  final InspectorConfig config;
  final ProbeTarget selected;

  /// The controller of the [selected] probe.
  final SliverProbeController probe;
  final ValueListenable<ScrollMetrics?> scrollMetrics;
  final ValueChanged<ProbeTarget> onSelect;
  final ValueChanged<InspectorConfig> onConfigChanged;
  final VoidCallback onScrollToStart;
  final VoidCallback onScrollToEnd;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const SectionLabel('Probe'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final ProbeTarget target in config.availableTargets)
              ChoiceChip(
                label: Text(target.label),
                selected: target == selected,
                showCheckmark: false,
                onSelected: (_) => onSelect(target),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          selected.sliverType,
          style: AppTheme.mono(text.bodySmall)
              .copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<SliverSnapshot?>(
          valueListenable: probe,
          builder: (context, snapshot, _) {
            if (snapshot == null) {
              return Text('Waiting for first layout…', style: text.bodySmall);
            }
            return SliverSnapshotView(snapshot: snapshot);
          },
        ),
        const SizedBox(height: 20),
        SectionLabel(
          'Scroll position',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              IconButton(
                tooltip: 'Scroll to start',
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                onPressed: onScrollToStart,
                icon: const Icon(Icons.vertical_align_top_rounded),
              ),
              IconButton(
                tooltip: 'Scroll to end',
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                onPressed: onScrollToEnd,
                icon: const Icon(Icons.vertical_align_bottom_rounded),
              ),
            ],
          ),
        ),
        ValueListenableBuilder<ScrollMetrics?>(
          valueListenable: scrollMetrics,
          builder: (context, metrics, _) {
            if (metrics == null || !metrics.hasContentDimensions) {
              return Text('No scroll position yet.', style: text.bodySmall);
            }
            return Column(
              children: <Widget>[
                ValueRow('pixels', formatExtent(metrics.pixels)),
                ValueRow(
                  'maxScrollExtent',
                  formatExtent(metrics.maxScrollExtent),
                ),
                ValueRow(
                  'viewportDimension',
                  formatExtent(metrics.viewportDimension),
                ),
                ValueRow('extentAfter', formatExtent(metrics.extentAfter)),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        const SectionLabel('Configuration'),
        const SizedBox(height: 10),
        _Labeled(
          label: 'Header',
          child: SegmentedButton<HeaderMode>(
            showSelectedIcon: false,
            segments: <ButtonSegment<HeaderMode>>[
              for (final HeaderMode mode in HeaderMode.values)
                ButtonSegment<HeaderMode>(value: mode, label: Text(mode.label)),
            ],
            selected: <HeaderMode>{config.headerMode},
            onSelectionChanged: (selection) =>
                onConfigChanged(config.copyWith(headerMode: selection.single)),
          ),
        ),
        const SizedBox(height: 12),
        _Labeled(
          label: 'Physics',
          child: SegmentedButton<PhysicsMode>(
            showSelectedIcon: false,
            segments: <ButtonSegment<PhysicsMode>>[
              for (final PhysicsMode mode in PhysicsMode.values)
                ButtonSegment<PhysicsMode>(
                  value: mode,
                  label: Text(mode.label),
                ),
            ],
            selected: <PhysicsMode>{config.physicsMode},
            onSelectionChanged: (selection) =>
                onConfigChanged(config.copyWith(physicsMode: selection.single)),
          ),
        ),
        const SizedBox(height: 12),
        _Labeled(
          label: 'List items: ${config.listItemCount}',
          child: Slider(
            value: config.listItemCount.toDouble(),
            min: InspectorConfig.minListItems.toDouble(),
            max: InspectorConfig.maxListItems.toDouble(),
            divisions:
                InspectorConfig.maxListItems - InspectorConfig.minListItems,
            label: '${config.listItemCount}',
            onChanged: (value) =>
                onConfigChanged(config.copyWith(listItemCount: value.round())),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text('Include grid sliver', style: text.bodyMedium),
          value: config.showGrid,
          onChanged: (value) =>
              onConfigChanged(config.copyWith(showGrid: value)),
        ),
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}
