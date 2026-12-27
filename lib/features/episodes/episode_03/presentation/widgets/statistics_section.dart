import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_theme.dart';
import 'metric_card.dart';

/// Three compact metrics: a Row of Expanded cards, nothing more.
class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 0),
      child: Row(
        spacing: 12,
        children: <Widget>[
          for (final DiscoveryMetric metric in DiscoveryCatalog.metrics)
            Expanded(child: MetricCard(metric: metric)),
        ],
      ),
    );
  }
}
