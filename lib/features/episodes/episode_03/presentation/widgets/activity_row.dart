import 'package:material_ui/material_ui.dart';

import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';

/// One event in the activity overview and the Activity timeline.
class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.activity});

  final DiscoveryActivity activity;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 20,
            backgroundColor: DiscoveryColors.elevated,
            child: Icon(
              activity.icon,
              size: 18,
              color: DiscoveryColors.secondary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(activity.title, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(activity.detail, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(activity.timeLabel, style: text.labelMedium),
        ],
      ),
    );
  }
}
