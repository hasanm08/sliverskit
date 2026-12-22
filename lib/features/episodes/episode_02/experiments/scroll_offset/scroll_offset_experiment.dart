import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/utilities/format.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../../../shared/slivers/sliver_probe.dart';

/// Experiment 1: increasing scrollOffset reveals a later slice of the sliver.
class ScrollOffsetExperiment extends StatelessWidget {
  const ScrollOffsetExperiment({
    super.key,
    required this.snapshot,
    required this.onScrollOffset,
    required this.maxScrollOffset,
  });

  final SliverSnapshot? snapshot;
  final ValueChanged<double> onScrollOffset;
  final double maxScrollOffset;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final SliverSnapshot? snapshot = this.snapshot;
    final double offset = snapshot?.constraints.scrollOffset ?? 0;
    final double extent = snapshot?.geometry.scrollExtent ?? 1;
    final double painted = snapshot?.geometry.paintExtent ?? 0;
    final double sliderMax = maxScrollOffset <= 0 ? 1 : maxScrollOffset;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('Experiment 1 · scroll offset'),
        const SizedBox(height: 8),
        Text(
          'scrollOffset is the sliver-local distance from the sliver\'s '
          'start to the first pixel the viewport still shows. Drag the '
          'slider or scroll the laboratory: the ticks painted on the '
          'protocol sliver move, and only the window from scrollOffset '
          'through scrollOffset + paintExtent remains visible.',
          style: text.bodySmall,
        ),
        const SizedBox(height: 10),
        _WindowDiagram(
          scrollExtent: extent,
          scrollOffset: offset,
          paintExtent: painted,
        ),
        const SizedBox(height: 8),
        Text(
          'scrollOffset ${formatExtent(offset)}   ·   '
          'visible ${formatExtent(offset)} → ${formatExtent(offset + painted)}',
          style: AppTheme.mono(text.bodySmall)
              .copyWith(color: AppColors.accent),
        ),
        Slider(
          value: offset.clamp(0, sliderMax),
          max: sliderMax,
          onChanged: onScrollOffset,
        ),
      ],
    );
  }
}

class _WindowDiagram extends StatelessWidget {
  const _WindowDiagram({
    required this.scrollExtent,
    required this.scrollOffset,
    required this.paintExtent,
  });

  final double scrollExtent;
  final double scrollOffset;
  final double paintExtent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      width: double.infinity,
      child: CustomPaint(
        painter: _WindowPainter(
          scrollExtent: scrollExtent,
          scrollOffset: scrollOffset,
          paintExtent: paintExtent,
        ),
      ),
    );
  }
}

class _WindowPainter extends CustomPainter {
  const _WindowPainter({
    required this.scrollExtent,
    required this.scrollOffset,
    required this.paintExtent,
  });

  final double scrollExtent;
  final double scrollOffset;
  final double paintExtent;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect track = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(4),
    );
    canvas.drawRRect(track, Paint()..color = AppColors.surfaceRaised);
    if (scrollExtent <= 0) {
      return;
    }
    final double start = (scrollOffset / scrollExtent).clamp(0.0, 1.0);
    final double end = ((scrollOffset + paintExtent) / scrollExtent).clamp(
      0.0,
      1.0,
    );
    canvas.drawRect(
      Rect.fromLTRB(size.width * start, 0, size.width * end, size.height),
      Paint()..color = AppColors.accent.withValues(alpha: 0.55),
    );
    canvas.drawRRect(
      track,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.outlineStrong,
    );
  }

  @override
  bool shouldRepaint(_WindowPainter oldDelegate) {
    return oldDelegate.scrollOffset != scrollOffset ||
        oldDelegate.paintExtent != paintExtent ||
        oldDelegate.scrollExtent != scrollExtent;
  }
}
