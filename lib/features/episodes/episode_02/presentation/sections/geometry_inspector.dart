import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/section_label.dart';
import '../../../../../shared/slivers/sliver_probe.dart';
import '../../../../../shared/visualizations/viewport_extent_bar.dart';
import '../../domain/explanations/protocol_explanations.dart';
import '../widgets/extent_indicators.dart';
import '../widgets/property_inspector.dart';

/// Live readout of the [SliverGeometry] a sliver returned to the viewport.
class GeometryInspector extends StatelessWidget {
  const GeometryInspector({super.key, required this.snapshot});

  final SliverSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final SliverSnapshot? snapshot = this.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('SliverGeometry · out'),
        const SizedBox(height: 8),
        Text(
          'The viewport uses this geometry to decide how far the user can '
          'scroll, where to paint the sliver, and where the next sliver '
          'begins. paintExtent and layoutExtent are allowed to differ.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        if (snapshot == null)
          Text(
            'Waiting for first layout…',
            style: Theme.of(context).textTheme.bodySmall,
          )
        else ...<Widget>[
          ViewportExtentBar(snapshot: snapshot),
          const SizedBox(height: 12),
          ExtentIndicators(snapshot: snapshot),
          const SizedBox(height: 8),
          ..._rows(snapshot.geometry),
        ],
      ],
    );
  }

  List<Widget> _rows(SliverGeometry g) {
    return <Widget>[
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('scrollExtent'),
        value: g.scrollExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('paintExtent'),
        value: g.paintExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('layoutExtent'),
        value: g.layoutExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('maxPaintExtent'),
        value: g.maxPaintExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('maxScrollObstructionExtent'),
        value: g.maxScrollObstructionExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('hitTestExtent'),
        value: g.hitTestExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('cacheExtent'),
        value: g.cacheExtent,
      ),
      PropertyInspector.extent(
        explanation: GeometryExplanations.byName('paintOrigin'),
        value: g.paintOrigin,
      ),
      PropertyInspector(
        explanation: GeometryExplanations.byName('hasVisualOverflow'),
        value: g.hasVisualOverflow.toString(),
      ),
    ];
  }
}
