import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';
import '../../theme/discovery_theme.dart';
import 'activity_row.dart';
import 'section_header.dart';

/// Weekly progress with the latest events.
class ActivityOverviewSection extends StatelessWidget {
  const ActivityOverviewSection({super.key});

  static const int _recentCount = 3;

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    final int done = DiscoveryCatalog.routesThisWeek;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        DiscoveryLayout.sectionGap - 12,
        gutter,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: 'Your week',
            detail: '$done of ${DiscoveryCatalog.weeklyGoal} routes',
          ),
          LinearProgressIndicator(
            value: done / DiscoveryCatalog.weeklyGoal,
            minHeight: 8,
            borderRadius: BorderRadius.circular(99),
            color: DiscoveryColors.accent,
            backgroundColor: DiscoveryColors.elevated,
            semanticsLabel: 'Weekly route goal',
          ),
          const SizedBox(height: 12),
          for (final DiscoveryActivity activity
              in DiscoveryCatalog.activity.take(_recentCount))
            ActivityRow(activity: activity),
        ],
      ),
    );
  }
}
