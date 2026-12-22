import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The layout input and output of one sliver for one layout pass.
@immutable
class SliverSnapshot {
  const SliverSnapshot({required this.constraints, required this.geometry});

  /// What the viewport (or parent sliver) passed down.
  final SliverConstraints constraints;

  /// What the sliver reported back.
  final SliverGeometry geometry;

  /// Main-axis distance from the viewport's leading edge to where this
  /// sliver starts painting.
  ///
  /// Derived from the constraints: the viewport has
  /// [SliverConstraints.viewportMainAxisExtent] pixels in total and
  /// [SliverConstraints.remainingPaintExtent] of them are still available to
  /// this sliver, so the difference was consumed by earlier slivers. The
  /// sliver's own [SliverGeometry.paintOrigin] then shifts the result.
  ///
  /// Only meaningful for slivers that are direct children of a viewport and
  /// in the forward growth direction.
  double get paintStart =>
      constraints.viewportMainAxisExtent -
      constraints.remainingPaintExtent +
      geometry.paintOrigin;

  /// Whether [other] describes the same layout result.
  ///
  /// [SliverGeometry] does not override `==`, so its fields are compared
  /// individually.
  bool sameLayoutAs(SliverSnapshot other) {
    final SliverGeometry a = geometry;
    final SliverGeometry b = other.geometry;
    return constraints == other.constraints &&
        a.scrollExtent == b.scrollExtent &&
        a.paintExtent == b.paintExtent &&
        a.paintOrigin == b.paintOrigin &&
        a.layoutExtent == b.layoutExtent &&
        a.maxPaintExtent == b.maxPaintExtent &&
        a.maxScrollObstructionExtent == b.maxScrollObstructionExtent &&
        a.hitTestExtent == b.hitTestExtent &&
        a.visible == b.visible &&
        a.hasVisualOverflow == b.hasVisualOverflow &&
        a.cacheExtent == b.cacheExtent &&
        a.crossAxisExtent == b.crossAxisExtent &&
        a.scrollOffsetCorrection == b.scrollOffsetCorrection;
  }
}

/// Receives the [SliverSnapshot]s recorded by a [SliverProbe].
///
/// The probe records a snapshot during layout, when it is illegal to mark
/// widgets as needing to build. The controller therefore defers
/// [notifyListeners] to the end of the current frame. Listeners that call
/// `setState` are rebuilt on the following frame, so a readout driven by
/// this controller trails the probed sliver by exactly one frame.
///
/// The owner that creates a controller must [dispose] it.
class SliverProbeController extends ChangeNotifier
    implements ValueListenable<SliverSnapshot?> {
  SliverSnapshot? _value;
  bool _notificationScheduled = false;
  bool _disposed = false;

  /// The most recent snapshot, or null before the first layout.
  @override
  SliverSnapshot? get value => _value;

  void _record(SliverSnapshot snapshot) {
    if (_disposed) {
      return;
    }
    final SliverSnapshot? previous = _value;
    if (previous != null && previous.sameLayoutAs(snapshot)) {
      return;
    }
    _value = snapshot;
    if (_notificationScheduled) {
      return;
    }
    _notificationScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notificationScheduled = false;
      if (!_disposed) {
        notifyListeners();
      }
    }, debugLabel: 'SliverProbeController.notify');
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Observes the sliver layout protocol of [sliver] without changing it.
///
/// The probe forwards its constraints to the child unchanged and adopts the
/// child's geometry unchanged, so wrapping a sliver in a probe has no effect
/// on layout, painting or hit testing. After every layout it records a
/// [SliverSnapshot] on [controller].
///
/// ```dart
/// SliverProbe(
///   controller: _listProbe,
///   sliver: SliverList.builder(itemBuilder: _buildItem),
/// )
/// ```
class SliverProbe extends SingleChildRenderObjectWidget {
  const SliverProbe({
    super.key,
    required this.controller,
    required Widget sliver,
  }) : super(child: sliver);

  final SliverProbeController controller;

  @override
  RenderSliverProbe createRenderObject(BuildContext context) {
    return RenderSliverProbe(controller: controller);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverProbe renderObject,
  ) {
    renderObject.controller = controller;
  }
}

/// Render object behind [SliverProbe].
class RenderSliverProbe extends RenderProxySliver {
  RenderSliverProbe({required this._controller, RenderSliver? child})
    : super(child);

  SliverProbeController get controller => _controller;
  SliverProbeController _controller;
  set controller(SliverProbeController value) {
    if (identical(value, _controller)) {
      return;
    }
    _controller = value;
    // A new controller has seen nothing yet, and swapping it does not
    // require a layout, so hand over the last result when there is one. A
    // non-null geometry implies constraints exist. Property setters run
    // during build; the controller defers its notification, so recording
    // here is safe.
    final SliverGeometry? currentGeometry = geometry;
    if (currentGeometry != null) {
      _controller._record(
        SliverSnapshot(constraints: constraints, geometry: currentGeometry),
      );
    }
  }

  @override
  void performLayout() {
    final RenderSliver? child = this.child;
    if (child == null) {
      geometry = SliverGeometry.zero;
    } else {
      child.layout(constraints, parentUsesSize: true);
      geometry = child.geometry;
    }
    _controller._record(
      SliverSnapshot(constraints: constraints, geometry: geometry!),
    );
  }
}
