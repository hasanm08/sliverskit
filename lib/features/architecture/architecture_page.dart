import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/constants/layout.dart';
import '../../core/widgets/panel.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/tag.dart';
import '../../shared/visualizations/viewport_schematic_diagram.dart';
import 'architecture_content.dart';

/// Explains the scrolling architecture from widget to render object.
class ArchitecturePage extends StatelessWidget {
  const ArchitecturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double inset = Layout.horizontalInset(constraints.maxWidth);
          final List<Widget> sections = <Widget>[
            Text('How a scroll view is built', style: text.headlineSmall),
            const SizedBox(height: Layout.gap8),
            Text(
              'Every scrolling widget in Flutter is the same pipeline with '
              'different slivers plugged in.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('The pipeline'),
            const SizedBox(height: Layout.gap12),
            for (int i = 0; i < ArchitectureContent.pipeline.length; i++)
              _StageRow(
                stage: ArchitectureContent.pipeline[i],
                isLast: i == ArchitectureContent.pipeline.length - 1,
              ),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('Viewport and cache regions'),
            const SizedBox(height: Layout.gap12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Drag the slider to move the viewport over the content. '
                    'The viewport lays out every sliver on each pass, but a '
                    'lazy sliver builds children only where it intersects '
                    'the viewport or the cache regions around it (250 '
                    'pixels each by default).',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: Layout.gap16),
                  const ViewportSchematicDiagram(),
                  const SizedBox(height: Layout.gap8),
                  Text(
                    'A simplified model for non-pinned slivers. Use the '
                    'Sliver Inspector for values from the real framework.',
                    style: text.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('SliverConstraints: what goes down'),
            const SizedBox(height: Layout.gap12),
            const _FieldPanel(fields: ArchitectureContent.constraints),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('SliverGeometry: what comes back'),
            const SizedBox(height: Layout.gap12),
            const _FieldPanel(fields: ArchitectureContent.geometry),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('Layout and paint flow'),
            const SizedBox(height: Layout.gap12),
            const _StepList(steps: ArchitectureContent.layoutAndPaintFlow),
            const SizedBox(height: Layout.gap32),
            const SectionLabel('Sliver child lifecycle'),
            const SizedBox(height: Layout.gap12),
            const _StepList(steps: ArchitectureContent.childLifecycle),
            const SizedBox(height: Layout.gap32),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRouter.playground),
                icon: const Icon(Icons.troubleshoot_rounded, size: 18),
                label: const Text('Inspect a live viewport'),
              ),
            ),
          ];
          return CustomScrollView(
            slivers: <Widget>[
              const SliverAppBar(
                pinned: true,
                title: Text('Architecture Explorer'),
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

class _StageRow extends StatelessWidget {
  const _StageRow({required this.stage, required this.isLast});

  final PipelineStage stage;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    stage.name,
                    style: AppTheme.mono(text.titleMedium)
                        .copyWith(color: AppColors.textPrimary),
                  ),
                  Tag(stage.layer, color: AppColors.accent),
                ],
              ),
              const SizedBox(height: 6),
              Text(stage.role, style: text.bodyMedium),
            ],
          ),
        ),
        if (!isLast)
          const ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Icon(
                Icons.arrow_downward_rounded,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ),
          ),
      ],
    );
  }
}

class _FieldPanel extends StatelessWidget {
  const _FieldPanel({required this.fields});

  final List<ProtocolField> fields;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < fields.length; i++) ...<Widget>[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    fields[i].name,
                    style: AppTheme.mono(text.bodyMedium)
                        .copyWith(color: AppColors.accent),
                  ),
                  const SizedBox(height: 4),
                  Text(fields[i].meaning, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepList extends StatelessWidget {
  const _StepList({required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        for (int i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Layout.gap12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 28,
                  child: Text(
                    '${i + 1}',
                    style: AppTheme.mono(text.bodyMedium)
                        .copyWith(color: AppColors.accent),
                  ),
                ),
                Expanded(child: Text(steps[i], style: text.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
