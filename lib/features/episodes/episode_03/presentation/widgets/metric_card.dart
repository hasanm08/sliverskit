import 'package:material_ui/material_ui.dart';

import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';

/// Compact statistic used in the three-up metrics row.
class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.metric});

  final DiscoveryMetric metric;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DiscoveryColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(metric.icon, size: 20, color: DiscoveryColors.accent),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(metric.value, style: text.headlineSmall),
                    const SizedBox(width: 6),
                    Text(
                      metric.trend,
                      style: text.labelMedium?.copyWith(
                        color: DiscoveryColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                metric.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
