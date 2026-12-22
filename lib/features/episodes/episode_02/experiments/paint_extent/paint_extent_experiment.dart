import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/utilities/format.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../../../../shared/slivers/sliver_probe.dart';
import '../../domain/models/lab_models.dart';

/// Experiment 2: remainingPaintExtent caps how much the sliver may paint.
class PaintExtentExperiment extends StatelessWidget {
  const PaintExtentExperiment({
    super.key,
    required this.snapshot,
    required this.precedingExtent,
    required this.onPrecedingExtent,
  });

  final SliverSnapshot? snapshot;
  final double precedingExtent;
  final ValueChanged<double> onPrecedingExtent;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final SliverSnapshot? snapshot = this.snapshot;
    final double remaining = snapshot?.constraints.remainingPaintExtent ?? 0;
    final double painted = snapshot?.geometry.paintExtent ?? 0;
    final double viewport = snapshot?.constraints.viewportMainAxisExtent ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('Experiment 2 · paint extent'),
        const SizedBox(height: 8),
        Text(
          'The viewport has a finite paint budget. Earlier slivers spend '
          'layoutExtent of that budget; this sliver receives what remains '
          'as remainingPaintExtent. paintExtent cannot exceed it. Grow the '
          'preceding block until the protocol sliver is pushed below the '
          'fold: remainingPaintExtent and paintExtent both reach zero, '
          'while scrollExtent stays unchanged.',
          style: text.bodySmall,
        ),
        const SizedBox(height: 10),
        _BudgetBar(viewport: viewport, remaining: remaining, painted: painted),
        const SizedBox(height: 8),
        Text(
          'remainingPaintExtent ${formatExtent(remaining)}   ·   '
          'paintExtent ${formatExtent(painted)}',
          style: AppTheme.mono(text.bodySmall)
              .copyWith(color: AppColors.accent),
        ),
        const SizedBox(height: 4),
        Text(
          'Preceding sliver extent: ${precedingExtent.round()}',
          style: text.bodySmall,
        ),
        Slider(
          value: precedingExtent.clamp(
            LabConfig.minPrecedingExtent,
            LabConfig.maxPrecedingExtent,
          ),
          min: LabConfig.minPrecedingExtent,
          max: LabConfig.maxPrecedingExtent,
          onChanged: onPrecedingExtent,
        ),
      ],
    );
  }
}

class _BudgetBar extends StatelessWidget {
  const _BudgetBar({
    required this.viewport,
    required this.remaining,
    required this.painted,
  });

  final double viewport;
  final double remaining;
  final double painted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      width: double.infinity,
      child: CustomPaint(
        painter: _BudgetPainter(
          viewport: viewport,
          remaining: remaining,
          painted: painted,
        ),
      ),
    );
  }
}

class _BudgetPainter extends CustomPainter {
  const _BudgetPainter({
    required this.viewport,
    required this.remaining,
    required this.painted,
  });

  final double viewport;
  final double remaining;
  final double painted;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)),
      Paint()..color = AppColors.surfaceRaised,
    );
    if (viewport <= 0) {
      return;
    }
    final double remainingWidth =
        (remaining / viewport).clamp(0.0, 1.0) * size.width;
    final double paintedWidth =
        (painted / viewport).clamp(0.0, 1.0) * size.width;
    // Remaining paint budget, measured from the trailing edge of the
    // already-consumed region.
    canvas.drawRect(
      Rect.fromLTWH(
        size.width - remainingWidth,
        0,
        remainingWidth,
        size.height,
      ),
      Paint()..color = AppColors.info.withValues(alpha: 0.25),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width - remainingWidth, 0, paintedWidth, size.height),
      Paint()..color = AppColors.accent.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(_BudgetPainter oldDelegate) {
    return oldDelegate.viewport != viewport ||
        oldDelegate.remaining != remaining ||
        oldDelegate.painted != painted;
  }
}
