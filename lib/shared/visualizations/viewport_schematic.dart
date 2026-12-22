import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// A box-like sliver in the schematic viewport model.
@immutable
class SchematicSliver {
  const SchematicSliver({required this.name, required this.extent})
    : assert(extent >= 0);

  final String name;

  /// The sliver's total main-axis size (its `scrollExtent`).
  final double extent;
}

/// The values the schematic model derives for one [SchematicSliver].
@immutable
class SchematicSliverLayout {
  const SchematicSliverLayout({
    required this.sliver,
    required this.precedingScrollExtent,
    required this.scrollOffset,
    required this.remainingPaintExtent,
    required this.paintExtent,
    required this.inCacheRegion,
  });

  final SchematicSliver sliver;

  /// Total scroll extent of the slivers before this one.
  final double precedingScrollExtent;

  /// How far this sliver's leading edge is scrolled past the viewport's
  /// leading edge; never negative.
  final double scrollOffset;

  /// Viewport pixels not yet claimed by earlier slivers.
  final double remainingPaintExtent;

  /// Viewport pixels this sliver paints.
  final double paintExtent;

  /// Whether any part of the sliver lies within the viewport or its cache
  /// regions, which is the area lazy slivers build children for.
  final bool inCacheRegion;

  bool get visible => paintExtent > 0;
}

/// Models how a viewport lays out a sequence of simple, non-pinned slivers.
///
/// This reproduces, for the forward growth direction, the arithmetic that
/// `RenderViewportBase.layoutChildSequence` and `RenderSliverToBoxAdapter`
/// perform:
///
///  * `scrollOffset = max(0, viewportOffset - precedingScrollExtent)`
///  * `remainingPaintExtent = viewportExtent - layout extent already used`
///  * `paintExtent = clamp(extent - scrollOffset, 0, remainingPaintExtent)`
///
/// It exists to drive diagrams. It intentionally ignores overlap, pinning,
/// scroll offset corrections and the reverse growth direction;
/// `test/shared/viewport_schematic_test.dart` checks it against the real
/// framework for the cases it does cover.
List<SchematicSliverLayout> layoutSchematic({
  required List<SchematicSliver> slivers,
  required double viewportExtent,
  required double scrollOffset,
  double cacheExtent = 250,
}) {
  assert(viewportExtent >= 0);
  assert(cacheExtent >= 0);
  final List<SchematicSliverLayout> result = <SchematicSliverLayout>[];
  double preceding = 0;
  double usedLayoutExtent = 0;
  for (final SchematicSliver sliver in slivers) {
    final double sliverScrollOffset = math.max(0, scrollOffset - preceding);
    final double remaining = math.max(0, viewportExtent - usedLayoutExtent);
    final double paintExtent = (sliver.extent - sliverScrollOffset).clamp(
      0.0,
      remaining,
    );
    final double start = preceding;
    final double end = preceding + sliver.extent;
    result.add(
      SchematicSliverLayout(
        sliver: sliver,
        precedingScrollExtent: preceding,
        scrollOffset: sliverScrollOffset,
        remainingPaintExtent: remaining,
        paintExtent: paintExtent,
        inCacheRegion:
            end > scrollOffset - cacheExtent &&
            start < scrollOffset + viewportExtent + cacheExtent,
      ),
    );
    preceding = end;
    usedLayoutExtent += paintExtent;
  }
  return result;
}

/// The largest scroll offset for [slivers] in a viewport of
/// [viewportExtent]; zero when the content fits.
double maxSchematicScrollOffset(
  List<SchematicSliver> slivers,
  double viewportExtent,
) {
  final double total = slivers.fold(0, (sum, sliver) => sum + sliver.extent);
  return math.max(0, total - viewportExtent);
}
