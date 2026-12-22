import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utilities/format.dart';
import 'viewport_schematic.dart';

/// An interactive diagram of a viewport moving over a strip of slivers.
///
/// A slider sets the scroll offset. The diagram shows the content strip to
/// scale, the viewport window, and the cache regions before and after it; a
/// table lists the values [layoutSchematic] derives for each sliver.
class ViewportSchematicDiagram extends StatefulWidget {
  const ViewportSchematicDiagram({
    super.key,
    this.slivers = defaultSlivers,
    this.viewportExtent = 480,
    this.cacheExtent = 250,
  });

  static const List<SchematicSliver> defaultSlivers = <SchematicSliver>[
    SchematicSliver(name: 'Header', extent: 160),
    SchematicSliver(name: 'Intro', extent: 200),
    SchematicSliver(name: 'List', extent: 900),
    SchematicSliver(name: 'Grid', extent: 520),
    SchematicSliver(name: 'Footer', extent: 160),
  ];

  final List<SchematicSliver> slivers;
  final double viewportExtent;
  final double cacheExtent;

  @override
  State<ViewportSchematicDiagram> createState() =>
      _ViewportSchematicDiagramState();
}

class _ViewportSchematicDiagramState extends State<ViewportSchematicDiagram> {
  double _scrollOffset = 0;

  @override
  void didUpdateWidget(ViewportSchematicDiagram oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scrollOffset = math.min(_scrollOffset, _maxOffset);
  }

  double get _maxOffset =>
      maxSchematicScrollOffset(widget.slivers, widget.viewportExtent);

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<SchematicSliverLayout> layouts = layoutSchematic(
      slivers: widget.slivers,
      viewportExtent: widget.viewportExtent,
      scrollOffset: _scrollOffset,
      cacheExtent: widget.cacheExtent,
    );
    final double maxOffset = _maxOffset;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 300,
          width: double.infinity,
          child: CustomPaint(
            painter: ViewportSchematicPainter(
              layouts: layouts,
              viewportExtent: widget.viewportExtent,
              scrollOffset: _scrollOffset,
              cacheExtent: widget.cacheExtent,
              labelStyle: text.labelSmall ?? const TextStyle(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Text('scroll offset', style: text.bodySmall),
            Expanded(
              child: Slider(
                value: _scrollOffset,
                max: maxOffset,
                semanticFormatterCallback: (value) => '${value.round()} pixels',
                onChanged: maxOffset == 0
                    ? null
                    : (value) => setState(() => _scrollOffset = value),
              ),
            ),
            SizedBox(
              width: 56,
              child: Text(
                formatExtent(_scrollOffset, fractionDigits: 0),
                textAlign: TextAlign.end,
                style: AppTheme.mono(text.bodySmall)
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _SchematicTable(layouts: layouts),
      ],
    );
  }
}

class _SchematicTable extends StatelessWidget {
  const _SchematicTable({required this.layouts});

  final List<SchematicSliverLayout> layouts;

  static String _stateOf(SchematicSliverLayout layout) {
    if (layout.visible) {
      return 'visible';
    }
    return layout.inCacheRegion ? 'cache region' : 'off-screen';
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle mono = AppTheme.mono(Theme.of(context).textTheme.bodySmall);
    final TextStyle head = mono.copyWith(color: AppColors.textTertiary);
    final TextStyle cell = mono.copyWith(color: AppColors.textPrimary);

    TableRow row(List<String> values, TextStyle style) {
      return TableRow(
        children: <Widget>[
          for (int i = 0; i < values.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                values[i],
                style: style,
                textAlign: i == 0 || i == values.length - 1
                    ? TextAlign.start
                    : TextAlign.end,
              ),
            ),
        ],
      );
    }

    return Table(
      columnWidths: const <int, TableColumnWidth>{
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(),
        3: FixedColumnWidth(16),
        4: FlexColumnWidth(1.4),
      },
      children: <TableRow>[
        row(const <String>[
          'sliver',
          'scrollOffset',
          'paintExtent',
          '',
          'state',
        ], head),
        for (final SchematicSliverLayout layout in layouts)
          row(<String>[
            layout.sliver.name,
            formatExtent(layout.scrollOffset, fractionDigits: 0),
            formatExtent(layout.paintExtent, fractionDigits: 0),
            '',
            _stateOf(layout),
          ], cell),
      ],
    );
  }
}

/// Paints the content strip, viewport window and cache regions.
class ViewportSchematicPainter extends CustomPainter {
  const ViewportSchematicPainter({
    required this.layouts,
    required this.viewportExtent,
    required this.scrollOffset,
    required this.cacheExtent,
    required this.labelStyle,
  });

  final List<SchematicSliverLayout> layouts;
  final double viewportExtent;
  final double scrollOffset;
  final double cacheExtent;
  final TextStyle labelStyle;

  static const double _gutter = 112;

  @override
  void paint(Canvas canvas, Size size) {
    final double total = layouts.fold(
      0,
      (sum, layout) => sum + layout.sliver.extent,
    );
    if (total <= 0 || size.isEmpty) {
      return;
    }
    final double scale = size.height / total;
    final double stripWidth = math.max(0, size.width - _gutter);
    final Rect strip = Rect.fromLTWH(0, 0, stripWidth, size.height);

    final double viewTop = scrollOffset * scale;
    final double viewBottom = (scrollOffset + viewportExtent) * scale;
    final double cacheTop = math.max(0, viewTop - cacheExtent * scale);
    final double cacheBottom = math.min(
      size.height,
      viewBottom + cacheExtent * scale,
    );

    final Paint idle = Paint()..color = AppColors.surfaceRaised;
    final Paint cached = Paint()..color = AppColors.accentMuted;
    final Paint visible = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.6);
    final Paint separator = Paint()
      ..color = AppColors.background
      ..strokeWidth = 2;

    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(strip, const Radius.circular(6)));
    for (final SchematicSliverLayout layout in layouts) {
      final double top = layout.precedingScrollExtent * scale;
      final double bottom = top + layout.sliver.extent * scale;
      canvas.drawRect(Rect.fromLTRB(0, top, stripWidth, bottom), idle);
      _fillBand(canvas, stripWidth, top, bottom, cacheTop, cacheBottom, cached);
      _fillBand(canvas, stripWidth, top, bottom, viewTop, viewBottom, visible);
      canvas.drawLine(Offset(0, bottom), Offset(stripWidth, bottom), separator);
      _label(
        canvas,
        layout.sliver.name,
        Offset(10, top),
        AppColors.textPrimary,
        centerWithin: bottom - top,
      );
    }
    canvas.restore();

    canvas.drawRect(
      Rect.fromLTRB(1, viewTop + 1, stripWidth - 1, viewBottom - 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.textPrimary,
    );

    final double labelX = stripWidth + 12;
    _bracket(
      canvas,
      stripWidth + 4,
      viewTop,
      viewBottom,
      AppColors.textPrimary,
    );
    _label(
      canvas,
      'viewport',
      Offset(labelX, (viewTop + viewBottom) / 2 - 7),
      AppColors.textPrimary,
    );
    if (viewTop - cacheTop > 14) {
      _bracket(canvas, stripWidth + 4, cacheTop, viewTop, AppColors.accent);
      _label(
        canvas,
        'cache',
        Offset(labelX, (cacheTop + viewTop) / 2 - 7),
        AppColors.accent,
      );
    }
    if (cacheBottom - viewBottom > 14) {
      _bracket(
        canvas,
        stripWidth + 4,
        viewBottom,
        cacheBottom,
        AppColors.accent,
      );
      _label(
        canvas,
        'cache',
        Offset(labelX, (viewBottom + cacheBottom) / 2 - 7),
        AppColors.accent,
      );
    }
  }

  /// Fills the part of the sliver band `[top, bottom]` that intersects
  /// `[from, to]`.
  void _fillBand(
    Canvas canvas,
    double width,
    double top,
    double bottom,
    double from,
    double to,
    Paint paint,
  ) {
    final double start = math.max(top, from);
    final double end = math.min(bottom, to);
    if (end > start) {
      canvas.drawRect(Rect.fromLTRB(0, start, width, end), paint);
    }
  }

  void _bracket(
    Canvas canvas,
    double x,
    double top,
    double bottom,
    Color color,
  ) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final Path path = Path()
      ..moveTo(x, top + 1)
      ..lineTo(x + 4, top + 1)
      ..lineTo(x + 4, bottom - 1)
      ..lineTo(x, bottom - 1);
    canvas.drawPath(path, paint);
  }

  /// Paints [text] at [offset]. With [centerWithin], the text is centered
  /// vertically in a band of that height starting at [offset], and skipped
  /// when the band is too short to hold it.
  void _label(
    Canvas canvas,
    String text,
    Offset offset,
    Color color, {
    double? centerWithin,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: color, letterSpacing: 0.2),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (centerWithin == null) {
      painter.paint(canvas, offset);
    } else if (painter.height + 4 <= centerWithin) {
      painter.paint(
        canvas,
        offset.translate(0, (centerWithin - painter.height) / 2),
      );
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(ViewportSchematicPainter oldDelegate) {
    return oldDelegate.scrollOffset != scrollOffset ||
        oldDelegate.viewportExtent != viewportExtent ||
        oldDelegate.cacheExtent != cacheExtent ||
        oldDelegate.labelStyle != labelStyle ||
        !listEquals(oldDelegate.layouts, layouts);
  }
}
