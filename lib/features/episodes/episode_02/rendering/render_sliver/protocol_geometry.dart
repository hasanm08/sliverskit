import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../../domain/models/lab_models.dart';

/// Pure constraint-to-geometry mapping used by [RenderProtocolSliver].
///
/// Keeping the arithmetic here, separate from painting, makes the protocol
/// testable without a viewport and documents exactly which constraint
/// fields each geometry field depends on.
///
/// Slivers do not receive [BoxConstraints]. A box is told "be this wide and
/// this tall". A sliver is told where it sits along the viewport's main
/// axis: how far it has already scrolled, how much paint space remains, and
/// how wide the cross axis is. The sliver answers with a [SliverGeometry].
@immutable
class ProtocolGeometry {
  const ProtocolGeometry._();

  /// Portion of `[from, to]` that lies inside the paint window.
  ///
  /// This is the same mapping as [RenderSliver.calculatePaintOffset]: the
  /// visible window starts at [SliverConstraints.scrollOffset] and extends
  /// for [SliverConstraints.remainingPaintExtent] pixels.
  static double paintOffset(
    SliverConstraints constraints, {
    required double from,
    required double to,
  }) {
    assert(from <= to);
    final double a = constraints.scrollOffset;
    final double b =
        constraints.scrollOffset + constraints.remainingPaintExtent;
    return clampDouble(
      clampDouble(to, a, b) - clampDouble(from, a, b),
      0.0,
      constraints.remainingPaintExtent,
    );
  }

  /// Portion of `[from, to]` that lies inside the cache window.
  ///
  /// The cache window starts at `scrollOffset + cacheOrigin` (cacheOrigin is
  /// zero or negative) and extends for [SliverConstraints.remainingCacheExtent].
  static double cacheOffset(
    SliverConstraints constraints, {
    required double from,
    required double to,
  }) {
    assert(from <= to);
    final double a = constraints.scrollOffset + constraints.cacheOrigin;
    final double b =
        constraints.scrollOffset + constraints.remainingCacheExtent;
    return clampDouble(
      clampDouble(to, a, b) - clampDouble(from, a, b),
      0.0,
      constraints.remainingCacheExtent,
    );
  }

  /// Geometry for a sliver whose natural main-axis size is [scrollExtent].
  ///
  /// Every field is derived from [constraints] and [scrollExtent]. Nothing
  /// is hardcoded: a zero remaining paint extent, a fully scrolled-off
  /// sliver and a pinned header each fall out of the same inputs.
  static SliverGeometry compute({
    required SliverConstraints constraints,
    required double scrollExtent,
    required ProtocolLayoutMode mode,
  }) {
    assert(scrollExtent >= 0);
    if (scrollExtent == 0) {
      return SliverGeometry.zero;
    }

    switch (mode) {
      case ProtocolLayoutMode.flowing:
        return _flowing(constraints, scrollExtent);
      case ProtocolLayoutMode.pinned:
        return _pinned(constraints, scrollExtent);
    }
  }

  /// Flowing sliver: the visible remainder is painted and also consumed as
  /// layout space, so the next sliver starts immediately after it.
  static SliverGeometry _flowing(
    SliverConstraints constraints,
    double scrollExtent,
  ) {
    // paintExtent: how much of this sliver is inside the remaining paint
    // window. Zero when remainingPaintExtent is 0 (below the fold) or when
    // scrollOffset has passed the end of the sliver.
    final double paintExtent = paintOffset(
      constraints,
      from: 0,
      to: scrollExtent,
    );

    // cacheExtent: the same idea over the larger cache window. Lazy slivers
    // use this to decide which children to keep alive.
    final double cacheExtent = cacheOffset(
      constraints,
      from: 0,
      to: scrollExtent,
    );

    return SliverGeometry(
      // Total scrollable length of this sliver, independent of the viewport.
      scrollExtent: scrollExtent,
      // Painted length this frame, never more than remainingPaintExtent.
      paintExtent: paintExtent,
      // Flowing slivers push the next sliver by the amount they paint.
      layoutExtent: paintExtent,
      // If this sliver were fully visible, this is how much it would paint.
      maxPaintExtent: scrollExtent,
      hitTestExtent: paintExtent,
      cacheExtent: cacheExtent,
      // True when any of the sliver lies outside the paint window: it is
      // either clipped by the viewport or partially scrolled off.
      hasVisualOverflow:
          scrollExtent > constraints.remainingPaintExtent ||
          constraints.scrollOffset > 0,
    );
  }

  /// Pinned sliver: painting stays at the leading edge while layout space
  /// shrinks with [SliverConstraints.scrollOffset].
  ///
  /// Formulas match `PinnedHeaderSliver` in the Flutter 3.50 framework.
  static SliverGeometry _pinned(
    SliverConstraints constraints,
    double scrollExtent,
  ) {
    // Layout space still owed to this sliver. Once the user has scrolled
    // through the whole header, this reaches zero and the next sliver is
    // free to occupy the viewport — even though the header is still painted.
    final double layoutExtent = clampDouble(
      scrollExtent - constraints.scrollOffset,
      0.0,
      constraints.remainingPaintExtent,
    );

    // A pinned sliver paints at the leading edge, shifted by any overlap
    // from an earlier pinned sliver. It keeps painting after it has
    // released its layout space.
    final double paintExtent = clampDouble(
      constraints.remainingPaintExtent - constraints.overlap,
      0.0,
      scrollExtent,
    );

    return SliverGeometry(
      scrollExtent: scrollExtent,
      paintExtent: paintExtent,
      // Later slivers see this overlap and paint underneath the pinned bar.
      paintOrigin: constraints.overlap,
      layoutExtent: layoutExtent,
      maxPaintExtent: scrollExtent,
      // The viewport treats this as permanently occupied paint space.
      maxScrollObstructionExtent: scrollExtent,
      hitTestExtent: paintExtent,
      cacheExtent: cacheOffset(constraints, from: 0, to: scrollExtent),
      hasVisualOverflow: true,
      visible: paintExtent > 0,
    );
  }

  /// Visible content range of a flowing sliver, in the sliver's own
  /// scroll coordinates.
  ///
  /// Used by the painter to shade the portion that `scrollOffset` has
  /// already consumed and the portion `paintExtent` currently reveals.
  static ({double start, double end}) visibleRange({
    required SliverConstraints constraints,
    required double scrollExtent,
  }) {
    final double start = clampDouble(constraints.scrollOffset, 0, scrollExtent);
    final double painted = paintOffset(constraints, from: 0, to: scrollExtent);
    return (start: start, end: math.min(scrollExtent, start + painted));
  }
}
