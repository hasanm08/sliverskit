import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_theme.dart';
import '../widgets/activity_row.dart';
import '../widgets/section_header.dart';
import '../widgets/weekly_goal_card.dart';

/// Activity: the weekly goal and a timeline.
class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    return CustomScrollView(
      key: const PageStorageKey<String>('lumen-activity'),
      slivers: <Widget>[
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 0),
            child: const WeeklyGoalCard(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              DiscoveryLayout.sectionGap,
              gutter,
              DiscoveryLayout.bottomInsetOf(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeader(title: 'Recent activity'),
                for (final DiscoveryActivity activity
                    in DiscoveryCatalog.activity)
                  ActivityRow(activity: activity),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
