import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/utilities/format.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../../../shared/slivers/sliver_probe.dart';
import '../../domain/models/lab_models.dart';

/// Experiment 3: layoutExtent, not paintExtent, displaces the next sliver.
class LayoutExtentExperiment extends StatelessWidget {
  const LayoutExtentExperiment({
    super.key,
    required this.snapshot,
    required this.mode,
    required this.onMode,
  });

  final SliverSnapshot? snapshot;
  final ProtocolLayoutMode mode;
  final ValueChanged<ProtocolLayoutMode> onMode;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final SliverSnapshot? snapshot = this.snapshot;
    final double paint = snapshot?.geometry.paintExtent ?? 0;
    final double layout = snapshot?.geometry.layoutExtent ?? 0;
    final bool split = (paint - layout).abs() > 0.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('Experiment 3 · layout extent'),
        const SizedBox(height: 8),
        Text(
          'paintExtent is what this sliver draws. layoutExtent is how far '
          'it pushes the next sliver. In flowing mode they match, so the '
          'next sliver starts where this one stops painting. In pinned '
          'mode paintExtent stays at the header height while layoutExtent '
          'falls to zero — the next sliver slides underneath.',
          style: text.bodySmall,
        ),
        const SizedBox(height: 10),
        SegmentedButton<ProtocolLayoutMode>(
          showSelectedIcon: false,
          segments: const <ButtonSegment<ProtocolLayoutMode>>[
            ButtonSegment<ProtocolLayoutMode>(
              value: ProtocolLayoutMode.flowing,
              label: Text('Flowing'),
            ),
            ButtonSegment<ProtocolLayoutMode>(
              value: ProtocolLayoutMode.pinned,
              label: Text('Pinned'),
            ),
          ],
          selected: <ProtocolLayoutMode>{mode},
          onSelectionChanged: (selection) => onMode(selection.single),
        ),
        const SizedBox(height: 10),
        Text(
          'paintExtent ${formatExtent(paint)}   ·   '
          'layoutExtent ${formatExtent(layout)}',
          style: AppTheme.mono(text.bodySmall)
              .copyWith(color: split ? AppColors.warning : AppColors.accent),
        ),
        const SizedBox(height: 6),
        Text(
          split
              ? 'The two extents have separated. Scroll further and watch '
                    'the sliver after the protocol header move up while the '
                    'header keeps painting.'
              : 'paintExtent and layoutExtent currently agree. Switch to '
                    'Pinned and scroll to separate them.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
