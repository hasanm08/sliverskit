import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../../../shared/slivers/sliver_probe.dart';
import '../../domain/models/lab_models.dart';
import '../sliver_proxies/protocol_recorder.dart';
import 'protocol_geometry.dart';

/// Colors used when painting a [ProtocolSliver].
@immutable
class ProtocolSliverPaint {
  const ProtocolSliverPaint({
    required this.fill,
    required this.border,
    required this.tick,
    required this.label,
    required this.accent,
  });

  final Color fill;
  final Color border;
  final Color tick;
  final Color label;
  final Color accent;
}

/// A leaf sliver that demonstrates the constraints-to-geometry protocol.
///
/// The widget owns no layout arithmetic. [RenderProtocolSliver] reads the
/// incoming [SliverConstraints], computes a [SliverGeometry] from them and
/// paints only the region that geometry allows.
class ProtocolSliver extends LeafRenderObjectWidget {
  const ProtocolSliver({
    super.key,
    required this.scrollExtent,
    required this.paintStyle,
    this.mode = ProtocolLayoutMode.flowing,
    this.recorder,
    this.label = 'ProtocolSliver',
  }) : assert(scrollExtent >= 0);

  /// Natural main-axis size of the sliver (`scrollExtent`).
  final double scrollExtent;

  final ProtocolLayoutMode mode;
  final ProtocolSliverPaint paintStyle;

  /// Optional recorder. The widget that creates one must dispose it.
  final ProtocolRecorder? recorder;

  final String label;

  @override
  RenderProtocolSliver createRenderObject(BuildContext context) {
    return RenderProtocolSliver(
      scrollExtent: scrollExtent,
      mode: mode,
      paintStyle: paintStyle,
      recorder: recorder,
      label: label,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderProtocolSliver renderObject,
  ) {
    renderObject
      ..scrollExtent = scrollExtent
      ..mode = mode
      ..paintStyle = paintStyle
      ..recorder = recorder
      ..label = label;
  }
}

/// Render object behind [ProtocolSliver].
///
/// `performLayout` is the entire protocol:
///
/// 1. Read `constraints` — the viewport's description of this sliver's
///    place in the scrollable.
/// 2. Compute geometry from those constraints and the sliver's own size.
/// 3. Assign `geometry` so the viewport can place later slivers, paint,
///    and hit-test.
class RenderProtocolSliver extends RenderSliver {
  RenderProtocolSliver({
    required this._scrollExtent,
    required this._mode,
    required this._paintStyle,
    required this._label,
    this._recorder,
  });

  double get scrollExtent => _scrollExtent;
  double _scrollExtent;
  set scrollExtent(double value) {
    assert(value >= 0);
    if (_scrollExtent == value) {
      return;
    }
    _scrollExtent = value;
    markNeedsLayout();
  }

  ProtocolLayoutMode get mode => _mode;
  ProtocolLayoutMode _mode;
  set mode(ProtocolLayoutMode value) {
    if (_mode == value) {
      return;
    }
    _mode = value;
    markNeedsLayout();
  }

  ProtocolSliverPaint get paintStyle => _paintStyle;
  ProtocolSliverPaint _paintStyle;
  set paintStyle(ProtocolSliverPaint value) {
    if (_paintStyle == value) {
      return;
    }
    _paintStyle = value;
    markNeedsPaint();
  }

  ProtocolRecorder? get recorder => _recorder;
  ProtocolRecorder? _recorder;
  set recorder(ProtocolRecorder? value) {
    if (identical(_recorder, value)) {
      return;
    }
    _recorder = value;
    final SliverGeometry? current = geometry;
    if (current != null) {
      _recorder?.record(
        SliverSnapshot(constraints: constraints, geometry: current),
      );
    }
  }

  String get label => _label;
  String _label;
  set label(String value) {
    if (_label == value) {
      return;
    }
    _label = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    // Constraints go in. The viewport (or a parent sliver) has already
    // filled `constraints` with this sliver's scroll position, remaining
    // paint space, cache window and cross-axis size.
    final SliverConstraints constraints = this.constraints;

    // Geometry comes out. Every field is a function of the constraints and
    // this sliver's natural size — never a constant unrelated to layout.
    geometry = ProtocolGeometry.compute(
      constraints: constraints,
      scrollExtent: _scrollExtent,
      mode: _mode,
    );

    // Record the pair the inspectors display. Notification is deferred so
    // widgets are not rebuilt during layout.
    _recorder?.record(
      SliverSnapshot(constraints: constraints, geometry: geometry!),
    );
  }

  @override
  bool hitTestSelf({
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    // The default hitTest already rejects points outside hitTestExtent and
    // the cross axis. A leaf sliver that paints must still accept the hit.
    return true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final SliverGeometry? geometry = this.geometry;
    if (geometry == null || !geometry.visible) {
      return;
    }

    final SliverConstraints constraints = this.constraints;
    final double paintExtent = geometry.paintExtent;
    if (paintExtent <= 0) {
      return;
    }

    // Paint only inside the region geometry reported. Clipping here is
    // what makes `paintExtent` observable: content outside it is not drawn.
    final bool vertical = constraints.axis == Axis.vertical;
    final Size size = vertical
        ? Size(constraints.crossAxisExtent, paintExtent)
        : Size(paintExtent, constraints.crossAxisExtent);
    final Offset origin = vertical
        ? offset + Offset(0, geometry.paintOrigin)
        : offset + Offset(geometry.paintOrigin, 0);
    final Rect bounds = origin & size;

    final Canvas canvas = context.canvas;
    canvas.save();
    canvas.clipRect(bounds);

    canvas.drawRect(bounds, Paint()..color = _paintStyle.fill);

    // Shade the portion that scrollOffset has already consumed. For a
    // flowing sliver that portion sits above the painted window; the
    // painter maps sliver coordinates into the painted rect.
    if (_mode == ProtocolLayoutMode.flowing && vertical) {
      _paintFlowingTicks(canvas, origin, size, constraints);
    } else if (vertical) {
      _paintPinnedChrome(canvas, origin, size);
    }

    canvas.drawRect(
      bounds.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _paintStyle.border,
    );

    _paintLabel(canvas, bounds, geometry);
    canvas.restore();
  }

  void _paintFlowingTicks(
    Canvas canvas,
    Offset origin,
    Size size,
    SliverConstraints constraints,
  ) {
    const double step = 40;
    final double scrollOffset = constraints.scrollOffset;
    final Paint tickPaint = Paint()
      ..color = _paintStyle.tick
      ..strokeWidth = 1;

    // Map sliver-local coordinates onto the painted window: local 0 is
    // scrollOffset pixels above the painted origin.
    for (double local = 0; local <= _scrollExtent; local += step) {
      final double y = origin.dy + (local - scrollOffset);
      if (y < origin.dy - 0.5 || y > origin.dy + size.height + 0.5) {
        continue;
      }
      canvas.drawLine(
        Offset(origin.dx, y),
        Offset(origin.dx + size.width, y),
        tickPaint,
      );
      final TextPainter tickLabel = TextPainter(
        text: TextSpan(
          text: local.toStringAsFixed(0),
          style: TextStyle(color: _paintStyle.label, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tickLabel.paint(canvas, Offset(origin.dx + 8, y + 3));
      tickLabel.dispose();
    }

    // Leading-edge marker: the first visible pixel of the sliver is the
    // one at `scrollOffset`.
    canvas.drawLine(
      origin,
      Offset(origin.dx + size.width, origin.dy),
      Paint()
        ..color = _paintStyle.accent
        ..strokeWidth = 2,
    );
  }

  void _paintPinnedChrome(Canvas canvas, Offset origin, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(origin.dx, origin.dy, 4, size.height),
      Paint()..color = _paintStyle.accent,
    );
  }

  void _paintLabel(Canvas canvas, Rect bounds, SliverGeometry geometry) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: _label,
            style: TextStyle(
              color: _paintStyle.accent,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text:
                '\npaint ${geometry.paintExtent.toStringAsFixed(0)}'
                '  ·  layout ${geometry.layoutExtent.toStringAsFixed(0)}'
                '  ·  scroll ${geometry.scrollExtent.toStringAsFixed(0)}',
            style: TextStyle(color: _paintStyle.label, fontSize: 11),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: math.max(0, bounds.width - 24));
    painter.paint(
      canvas,
      Offset(
        bounds.left + 12,
        bounds.top + (bounds.height - painter.height) / 2,
      ),
    );
    painter.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('scrollExtent', scrollExtent));
    properties.add(EnumProperty<ProtocolLayoutMode>('mode', mode));
  }
}
