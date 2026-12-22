import 'package:material_ui/material_ui.dart';

import '../../../../../shared/slivers/sliver_probe.dart';
import '../../domain/models/lab_models.dart';
import '../../experiments/layout_extent/layout_extent_experiment.dart';
import '../../experiments/paint_extent/paint_extent_experiment.dart';
import '../../experiments/scroll_offset/scroll_offset_experiment.dart';

/// Hosts the three visual experiments against the live protocol snapshot.
class ExperimentsSection extends StatelessWidget {
  const ExperimentsSection({
    super.key,
    required this.config,
    required this.snapshot,
    required this.maxScrollOffset,
    required this.onConfigChanged,
    required this.onScrollPixels,
  });

  final LabConfig config;
  final SliverSnapshot? snapshot;
  final double maxScrollOffset;
  final ValueChanged<LabConfig> onConfigChanged;
  final ValueChanged<double> onScrollPixels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            _ExperimentChip(
              label: 'Lab',
              selected: config.experiment == LabExperiment.laboratory,
              onTap: () => onConfigChanged(
                config.copyWith(experiment: LabExperiment.laboratory),
              ),
            ),
            _ExperimentChip(
              label: '1 · Offset',
              selected: config.experiment == LabExperiment.scrollOffset,
              onTap: () => onConfigChanged(
                config.copyWith(experiment: LabExperiment.scrollOffset),
              ),
            ),
            _ExperimentChip(
              label: '2 · Paint',
              selected: config.experiment == LabExperiment.paintExtent,
              onTap: () => onConfigChanged(
                config.copyWith(experiment: LabExperiment.paintExtent),
              ),
            ),
            _ExperimentChip(
              label: '3 · Layout',
              selected: config.experiment == LabExperiment.layoutExtent,
              onTap: () => onConfigChanged(
                config.copyWith(
                  experiment: LabExperiment.layoutExtent,
                  protocolMode: ProtocolLayoutMode.pinned,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        switch (config.experiment) {
          LabExperiment.laboratory => Text(
            'The laboratory viewport mixes a SliverAppBar, the custom '
            'protocol sliver, a SliverGrid and a SliverList. Select a '
            'sliver above to inspect its constraints and geometry. Open an '
            'experiment to isolate one field of the protocol.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          LabExperiment.scrollOffset => ScrollOffsetExperiment(
            snapshot: snapshot,
            maxScrollOffset: maxScrollOffset,
            onScrollOffset: onScrollPixels,
          ),
          LabExperiment.paintExtent => PaintExtentExperiment(
            snapshot: snapshot,
            precedingExtent: config.precedingExtent,
            onPrecedingExtent: (value) =>
                onConfigChanged(config.copyWith(precedingExtent: value)),
          ),
          LabExperiment.layoutExtent => LayoutExtentExperiment(
            snapshot: snapshot,
            mode: config.protocolMode,
            onMode: (mode) =>
                onConfigChanged(config.copyWith(protocolMode: mode)),
          ),
        },
      ],
    );
  }
}

class _ExperimentChip extends StatelessWidget {
  const _ExperimentChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}
