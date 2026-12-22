import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/panel.dart';
import '../../../core/widgets/tag.dart';
import '../../../shared/models/episode.dart';
import '../../../shared/models/episode_presentation.dart';

/// A catalog entry for one [Episode].
class EpisodeTile extends StatelessWidget {
  const EpisodeTile({super.key, required this.episode, required this.onTap});

  final Episode episode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Episode ${episode.number}',
      child: Panel(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 44,
              child: Text(
                episode.paddedNumber,
                style: AppTheme.mono(text.headlineSmall)
                    .copyWith(color: AppColors.accent),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(episode.shortTitle, style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    episode.description,
                    style: text.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      Tag(
                        episode.difficulty.label,
                        color: episode.difficulty.color,
                      ),
                      Tag(episode.status.label, color: episode.status.color),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
