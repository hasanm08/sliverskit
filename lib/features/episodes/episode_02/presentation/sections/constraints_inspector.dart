import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/section_label.dart';
import '../../../../../shared/slivers/sliver_probe.dart';
import '../../domain/explanations/protocol_explanations.dart';
import '../widgets/property_inspector.dart';

/// Live readout of the [SliverConstraints] captured from a real layout.
class ConstraintsInspector extends StatelessWidget {
  const ConstraintsInspector({super.key, required this.snapshot});

  final SliverSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final SliverSnapshot? snapshot = this.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('SliverConstraints · in'),
        const SizedBox(height: 8),
        Text(
          'Captured from the render object during performLayout. These are '
          'not BoxConstraints: there is no min/max width and height. The '
          'viewport describes a main axis and a cross axis.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        if (snapshot == null)
          Text(
            'Waiting for first layout…',
            style: Theme.of(context).textTheme.bodySmall,
          )
        else
          ..._rows(snapshot.constraints),
      ],
    );
  }

  List<Widget> _rows(SliverConstraints c) {
    return <Widget>[
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('scrollOffset'),
        value: c.scrollOffset,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('precedingScrollExtent'),
        value: c.precedingScrollExtent,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('overlap'),
        value: c.overlap,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('remainingPaintExtent'),
        value: c.remainingPaintExtent,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('crossAxisExtent'),
        value: c.crossAxisExtent,
      ),
      PropertyInspector(
        explanation: ConstraintExplanations.byName('crossAxisDirection'),
        value: c.crossAxisDirection.name,
      ),
      PropertyInspector(
        explanation: ConstraintExplanations.byName('axisDirection'),
        value: c.axisDirection.name,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('viewportMainAxisExtent'),
        value: c.viewportMainAxisExtent,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('remainingCacheExtent'),
        value: c.remainingCacheExtent,
      ),
      PropertyInspector.extent(
        explanation: ConstraintExplanations.byName('cacheOrigin'),
        value: c.cacheOrigin,
      ),
    ];
  }
}
