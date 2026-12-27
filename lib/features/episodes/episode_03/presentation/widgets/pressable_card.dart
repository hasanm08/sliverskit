import 'package:material_ui/material_ui.dart';

import '../../theme/discovery_colors.dart';

/// A tappable surface that settles slightly while it is pressed.
///
/// The pressed state is local, so a press never rebuilds the scroll view.
class PressableCard extends StatefulWidget {
  const PressableCard({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 20,
  });

  final Widget child;
  final VoidCallback onTap;
  final double radius;

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Material(
          color: DiscoveryColors.surface,
          borderRadius: BorderRadius.circular(widget.radius),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.passthrough,
            children: <Widget>[
              widget.child,
              // The ink sits above the child so it stays visible on artwork.
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      onTap: widget.onTap,
                      onHighlightChanged: (bool pressed) =>
                          setState(() => _pressed = pressed),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
