import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';

/// Animated diagram of the sliver layout protocol.
///
/// Constraints travel from the viewport to the sliver. Geometry travels
/// back. The two directions use opposite motion and different accents so
/// the two-way conversation is visible without reading the labels.
class ProtocolFlow extends StatefulWidget {
  const ProtocolFlow({super.key});

  @override
  State<ProtocolFlow> createState() => _ProtocolFlowState();
}

class _ProtocolFlowState extends State<ProtocolFlow>
    with SingleTickerProviderStateMixin {
  static const int _cycles = 3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  int _completedCycles = 0;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    _completedCycles++;
    if (_completedCycles < _cycles) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _ProtocolFlowPainter(
            progress: reduceMotion ? 0.75 : _controller.value,
          ),
          child: const SizedBox(height: 92, width: double.infinity),
        );
      },
    );
  }
}

class _ProtocolFlowPainter extends CustomPainter {
  const _ProtocolFlowPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const List<_Node> nodes = <_Node>[
      _Node(0.08, 'Viewport'),
      _Node(0.32, 'Constraints'),
      _Node(0.56, 'Sliver'),
      _Node(0.80, 'Geometry'),
    ];

    final double y = size.height * 0.42;
    final Paint track = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(size.width * 0.08, y),
      Offset(size.width * 0.92, y),
      track,
    );

    // Incoming constraints: left to right, teal.
    final double inbound = progress < 0.5 ? progress * 2 : 1;
    _drawPacket(
      canvas,
      size,
      y - 10,
      start: 0.08,
      end: 0.56,
      t: inbound,
      color: AppColors.accent,
    );

    // Outgoing geometry: right to left, info blue. Starts after inbound.
    final double outbound = progress < 0.5 ? 0 : (progress - 0.5) * 2;
    _drawPacket(
      canvas,
      size,
      y + 10,
      start: 0.56,
      end: 0.92,
      t: outbound,
      color: AppColors.info,
      reverse: true,
    );

    for (final _Node node in nodes) {
      final Offset center = Offset(size.width * node.x, y);
      canvas.drawCircle(center, 7, Paint()..color = AppColors.surfaceRaised);
      canvas.drawCircle(
        center,
        7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.outlineStrong,
      );
      final TextPainter label = TextPainter(
        text: TextSpan(
          text: node.label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            fontFamilyFallback: AppTheme.monoFontFallback,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(center.dx - label.width / 2, y + 16));
      label.dispose();
    }

    // Closing hop: geometry returns to the viewport, drawn as a caption.
    final TextPainter back = TextPainter(
      text: const TextSpan(
        text: 'constraints in   ·   geometry out',
        style: TextStyle(color: AppColors.textTertiary, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    back.paint(canvas, Offset((size.width - back.width) / 2, 0));
    back.dispose();
  }

  void _drawPacket(
    Canvas canvas,
    Size size,
    double y, {
    required double start,
    required double end,
    required double t,
    required Color color,
    bool reverse = false,
  }) {
    final double from = reverse ? end : start;
    final double to = reverse ? start : end;
    final double x = size.width * (from + (to - from) * t.clamp(0.0, 1.0));
    canvas.drawCircle(Offset(x, y), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ProtocolFlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _Node {
  const _Node(this.x, this.label);

  final double x;
  final String label;
}
