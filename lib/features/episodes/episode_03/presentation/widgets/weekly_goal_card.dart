import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';

/// Goal summary with one bar per day.
class WeeklyGoalCard extends StatelessWidget {
  const WeeklyGoalCard({super.key});

  static const double _unitHeight = 28;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int done = DiscoveryCatalog.routesThisWeek;
    final int left = DiscoveryCatalog.weeklyGoal - done;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DiscoveryColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('$done evening routes', style: text.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '$left more to reach your goal of '
              '${DiscoveryCatalog.weeklyGoal}.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final DailyRoutes day in DiscoveryCatalog.week)
                  Expanded(child: _DayBar(day: day)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day});

  final DailyRoutes day;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool empty = day.count == 0;
    return Semantics(
      label: '${day.day}, ${day.count} routes',
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          if (!empty) Text('${day.count}', style: text.labelMedium),
          const SizedBox(height: 6),
          Container(
            width: 24,
            height: empty ? 4 : day.count * WeeklyGoalCard._unitHeight,
            decoration: BoxDecoration(
              color: empty ? DiscoveryColors.divider : DiscoveryColors.accent,
              borderRadius: BorderRadius.circular(empty ? 2 : 6),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(day.day, style: text.labelMedium),
          ),
        ],
      ),
    );
  }
}
