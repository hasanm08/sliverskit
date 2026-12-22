import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/panel.dart';
import '../../../shared/models/episode.dart';
import '../../../shared/models/episode_presentation.dart';

/// Series progress: a completion bar plus one status cell per episode.
class ProgressOverview extends StatelessWidget {
  const ProgressOverview({super.key, required this.episodes});

  final List<Episode> episodes;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int complete = episodes
        .where((episode) => episode.status == EpisodeStatus.complete)
        .length;
    final double progress = episodes.isEmpty ? 0 : complete / episodes.length;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                '$complete / ${episodes.length}',
                style: AppTheme.mono(text.headlineSmall)
                    .copyWith(color: AppColors.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('episodes implemented', style: text.bodyMedium),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              semanticsLabel: 'Series progress',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (final Episode episode in episodes)
                Expanded(child: _StatusCell(episode: episode)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({required this.episode});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final Color color = episode.status.color;
    return Tooltip(
      message:
          'Episode ${episode.paddedNumber}: ${episode.shortTitle} — '
          '${episode.status.label}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 4,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: episode.status == EpisodeStatus.planned ? 0.35 : 1,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              episode.paddedNumber,
              style: AppTheme.mono(Theme.of(context).textTheme.labelSmall)
                  .copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
