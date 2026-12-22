import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/utilities/format.dart';
import '../../../../../shared/slivers/sliver_probe.dart';

/// Color-coded bars that map geometry onto the sliver and the viewport.
///
///  * scrollExtent — total scrollable space of the sliver
///  * paintExtent — currently painted space
///  * layoutExtent — layout space consumed, which displaces the next sliver
///  * maxPaintExtent — paint space if the window were unbounded
///  * cacheExtent — cache space filled
class ExtentIndicators extends StatelessWidget {
  const ExtentIndicators({super.key, required this.snapshot});

  final SliverSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final SliverGeometry g = snapshot.geometry;
    final double scale = math.max(
      1,
      math.max(g.scrollExtent, math.max(g.maxPaintExtent, g.cacheExtent)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _ExtentBar(
          label: 'scrollExtent',
          hint: 'total scrollable space',
          value: g.scrollExtent,
          scale: scale,
          color: AppColors.textSecondary,
        ),
        _ExtentBar(
          label: 'maxPaintExtent',
          hint: 'maximum paint space',
          value: g.maxPaintExtent,
          scale: scale,
          color: AppColors.warning,
        ),
        _ExtentBar(
          label: 'cacheExtent',
          hint: 'cache space filled',
          value: g.cacheExtent,
          scale: scale,
          color: AppColors.info,
        ),
        _ExtentBar(
          label: 'paintExtent',
          hint: 'currently painted space',
          value: g.paintExtent,
          scale: scale,
          color: AppColors.accent,
        ),
        _ExtentBar(
          label: 'layoutExtent',
          hint: 'layout space consumed',
          value: g.layoutExtent,
          scale: scale,
          color: AppColors.textPrimary,
        ),
      ],
    );
  }
}

class _ExtentBar extends StatelessWidget {
  const _ExtentBar({
    required this.label,
    required this.hint,
    required this.value,
    required this.scale,
    required this.color,
  });

  final String label;
  final String hint;
  final double value;
  final double scale;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double fraction = value.isFinite
        ? (value / scale).clamp(0.0, 1.0)
        : 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '$label  ·  $hint',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textTertiary),
                ),
              ),
              Text(
                formatExtent(value),
                style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
                    .copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 8,
            width: double.infinity,
            child: CustomPaint(
              painter: _BarPainter(fraction: fraction, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect track = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(3),
    );
    canvas.drawRRect(track, Paint()..color = AppColors.surfaceRaised);
    if (fraction > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width * fraction, size.height),
          const Radius.circular(3),
        ),
        Paint()..color = color.withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) {
    return oldDelegate.fraction != fraction || oldDelegate.color != color;
  }
}
