import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/constants/layout.dart';
import '../../core/widgets/copyable_value.dart';
import '../../core/widgets/panel.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/tag.dart';
import '../../shared/models/episode.dart';
import '../../shared/models/episode_catalog.dart';
import '../../shared/models/episode_presentation.dart';
import 'episode_demos.dart';

/// The explorer page for a single [Episode].
class EpisodePage extends StatelessWidget {
  const EpisodePage({super.key, required this.episode, this.demoBuilder});

  final Episode episode;

  /// Overrides the registered demo. Intended for tests.
  final WidgetBuilder? demoBuilder;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final WidgetBuilder? demo = demoBuilder ?? EpisodeDemos.of(episode.number);
    final Episode? previous = EpisodeCatalog.byNumber(episode.number - 1);
    final Episode? next = EpisodeCatalog.byNumber(episode.number + 1);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double inset = Layout.horizontalInset(constraints.maxWidth);
          final List<Widget> sections = <Widget>[
            Text(episode.title, style: text.headlineSmall),
            const SizedBox(height: Layout.gap12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                Tag(episode.difficulty.label, color: episode.difficulty.color),
                Tag(episode.status.label, color: episode.status.color),
                Tag('Phase ${episode.phase}'),
              ],
            ),
            const SizedBox(height: Layout.gap16),
            Text(episode.description, style: text.bodyLarge),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('Learning objectives'),
            const SizedBox(height: Layout.gap12),
            for (final String objective in episode.objectives)
              _Objective(objective),
            const SizedBox(height: Layout.gap24),
            const SectionLabel('Live demonstration'),
            const SizedBox(height: Layout.gap12),
            _DemoPanel(episode: episode, demo: demo),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('Architecture'),
            const SizedBox(height: Layout.gap12),
            for (final ArchitectureNote note in episode.architectureNotes)
              Padding(
                padding: const EdgeInsets.only(bottom: Layout.gap12),
                child: _NotePanel(note: note),
              ),
            const SizedBox(height: Layout.gap16),
            const SectionLabel('Topics'),
            const SizedBox(height: Layout.gap12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final String topic in episode.topics) Tag(topic),
              ],
            ),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('Source reference'),
            const SizedBox(height: Layout.gap8),
            CopyableValue(label: 'Code', value: episode.sourcePath),
            CopyableValue(label: 'Notes', value: episode.docsPath),
            const SizedBox(height: Layout.gap32),
            _EpisodeNavigation(previous: previous, next: next),
          ];

          return CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                pinned: true,
                title: Text(
                  'Episode ${episode.paddedNumber}',
                  style: AppTheme.mono(text.titleMedium),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  inset,
                  Layout.gap16,
                  inset,
                  Layout.gap48,
                ),
                sliver: SliverList.list(children: sections),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Objective extends StatelessWidget {
  const _Objective(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Layout.gap8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.check_rounded, size: 16, color: AppColors.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _DemoPanel extends StatelessWidget {
  const _DemoPanel({required this.episode, required this.demo});

  final Episode episode;
  final WidgetBuilder? demo;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final WidgetBuilder? demo = this.demo;
    if (demo == null) {
      return Panel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.schedule_rounded,
              size: 20,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Not implemented yet', style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'This demonstration is scheduled for development phase '
                    '${episode.phase}. The Sliver Inspector covers the '
                    'underlying protocol today.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRouter.playground),
                    icon: const Icon(Icons.troubleshoot_rounded, size: 18),
                    label: const Text('Open Sliver Inspector'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Panel(
      borderColor: AppColors.accentMuted,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'Run the demonstration for this episode.',
              style: text.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                settings: RouteSettings(
                  name: '${AppRouter.episode(episode.number)}/demo',
                ),
                builder: demo,
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('Launch demo'),
          ),
        ],
      ),
    );
  }
}

class _NotePanel extends StatelessWidget {
  const _NotePanel({required this.note});

  final ArchitectureNote note;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(note.heading, style: text.titleMedium),
          const SizedBox(height: 6),
          Text(note.body, style: text.bodyMedium),
        ],
      ),
    );
  }
}

class _EpisodeNavigation extends StatelessWidget {
  const _EpisodeNavigation({required this.previous, required this.next});

  final Episode? previous;
  final Episode? next;

  void _open(BuildContext context, Episode episode) {
    // Replace instead of push so "back" always returns to the catalog.
    Navigator.of(context)
        .pushReplacementNamed(AppRouter.episode(episode.number));
  }

  @override
  Widget build(BuildContext context) {
    final Episode? previous = this.previous;
    final Episode? next = this.next;
    return Row(
      children: <Widget>[
        if (previous != null)
          TextButton.icon(
            onPressed: () => _open(context, previous),
            icon: const Icon(Icons.arrow_back_rounded, size: 16),
            label: Text('Episode ${previous.paddedNumber}'),
          ),
        const Spacer(),
        if (next != null)
          TextButton.icon(
            onPressed: () => _open(context, next),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text('Episode ${next.paddedNumber}'),
          ),
      ],
    );
  }
}
