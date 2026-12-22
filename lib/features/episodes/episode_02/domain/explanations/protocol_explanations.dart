import 'package:flutter/foundation.dart';

/// Teaching copy for one protocol field.
///
/// Every inspector row answers the three questions the episode is built
/// around: what the value is, why the viewport needs it, and what happens
/// when it changes — including as the user scrolls.
@immutable
class ProtocolExplanation {
  const ProtocolExplanation({
    required this.name,
    required this.what,
    required this.why,
    required this.ifChanged,
    required this.scrolling,
  });

  final String name;
  final String what;
  final String why;
  final String ifChanged;
  final String scrolling;
}

/// Explanations for the [SliverConstraints] fields the inspector shows.
abstract final class ConstraintExplanations {
  static const List<ProtocolExplanation> all = <ProtocolExplanation>[
    ProtocolExplanation(
      name: 'scrollOffset',
      what:
          'How far this sliver\'s leading edge has passed the viewport\'s '
          'leading edge. Zero while the sliver is still entirely ahead of '
          'the window; equal to scrollExtent once it has fully left.',
      why:
          'A sliver is not given a top and a height. scrollOffset is how it '
          'learns which of its own content currently sits at the edge of '
          'the window, so it can paint and hit-test the right portion.',
      ifChanged:
          'As scrollOffset grows, a flowing sliver paints a later slice of '
          'itself and its paintExtent usually shrinks. Past scrollExtent '
          'the sliver is off-screen and paintExtent is zero.',
      scrolling:
          'Increases as you scroll this sliver off the leading edge. Stays '
          'at zero while the sliver has not yet reached that edge.',
    ),
    ProtocolExplanation(
      name: 'precedingScrollExtent',
      what:
          'The sum of scrollExtent of every sliver laid out before this '
          'one. Infinite when an earlier sliver has unbounded content.',
      why:
          'The viewport has one scroll position. precedingScrollExtent lets '
          'it convert that global offset into this sliver\'s local '
          'scrollOffset: max(0, viewportOffset − precedingScrollExtent).',
      ifChanged:
          'If an earlier sliver grows, this value grows and this sliver\'s '
          'scrollOffset shrinks for the same viewport offset — the sliver '
          'appears later in the scrollable.',
      scrolling:
          'Does not change with scrolling. It changes when earlier slivers '
          'change their scrollExtent, for example a collapsing header.',
    ),
    ProtocolExplanation(
      name: 'overlap',
      what:
          'How many pixels of this sliver are covered by a pinned sliver '
          'that was laid out before it. Zero for ordinary flowing slivers.',
      why:
          'Pinned headers keep painting without consuming layout space. '
          'Later slivers need overlap so they can paint underneath the '
          'header or start below it, using paintOrigin.',
      ifChanged:
          'A larger overlap means more of this sliver is hidden behind a '
          'pinned predecessor. paintOrigin often becomes equal to overlap.',
      scrolling:
          'Becomes non-zero when a preceding pinned header is overlapping '
          'content. Returns to zero once that header has released the pin '
          'or this sliver has scrolled clear of it.',
    ),
    ProtocolExplanation(
      name: 'remainingPaintExtent',
      what:
          'Viewport pixels still available for painting after earlier '
          'slivers have taken their layoutExtent.',
      why:
          'The viewport is finite. Each sliver may paint at most this many '
          'pixels; anything beyond is below the fold and must report '
          'paintExtent no larger than remainingPaintExtent.',
      ifChanged:
          'If remainingPaintExtent drops to zero, the sliver is off-screen '
          'even if scrollOffset is still zero. paintExtent must be zero.',
      scrolling:
          'Grows as earlier slivers scroll away and release layout space. '
          'Shrinks as earlier slivers enter the window and consume it. '
          'Equals viewportMainAxisExtent when this sliver is first and the '
          'viewport is at rest.',
    ),
    ProtocolExplanation(
      name: 'crossAxisExtent',
      what:
          'The size of the viewport on the axis perpendicular to scrolling. '
          'For a vertical list this is the width.',
      why:
          'Slivers are tight on the cross axis. A list row or a custom '
          'paint uses this as its width; there is no separate maxWidth.',
      ifChanged:
          'Rotating the device or resizing the window changes this value '
          'and forces every sliver to lay out again.',
      scrolling:
          'Unaffected by scrolling. Changes only when the viewport\'s '
          'cross-axis size changes.',
    ),
    ProtocolExplanation(
      name: 'crossAxisDirection',
      what:
          'The direction of increasing cross-axis coordinates, usually '
          'AxisDirection.right in a left-to-right vertical list.',
      why:
          'Hit testing reports a crossAxisPosition measured from the '
          'cross-axis origin. The direction tells the sliver which edge '
          'that origin is.',
      ifChanged:
          'A change of text direction or axis can flip this value and '
          'mirror how children are placed across the sliver.',
      scrolling: 'Unaffected by scrolling.',
    ),
    ProtocolExplanation(
      name: 'axisDirection',
      what:
          'The direction of the main axis: down for a typical vertical '
          'CustomScrollView, right for a horizontal one.',
      why:
          'Slivers operate along a main axis and a cross axis, not in a '
          'box with four independent edges. Paint offsets and hit-test '
          'mainAxisPosition are measured in this direction after applying '
          'growthDirection.',
      ifChanged:
          'Switching a scroll view from vertical to horizontal swaps which '
          'screen dimension is the main axis. The same geometry numbers '
          'then describe width instead of height.',
      scrolling: 'Unaffected by scrolling.',
    ),
    ProtocolExplanation(
      name: 'viewportMainAxisExtent',
      what:
          'The size of the viewport along the scroll axis. For a vertical '
          'list this is the height of the visible window.',
      why:
          'Slivers need the window size to reason about visibility, cache '
          'and pinned obstruction. remainingPaintExtent starts from this '
          'value and is reduced by earlier slivers.',
      ifChanged:
          'A taller viewport raises remainingPaintExtent for slivers that '
          'were previously below the fold, so they begin to paint.',
      scrolling:
          'Unaffected by scrolling. Changes when the viewport is resized.',
    ),
    ProtocolExplanation(
      name: 'remainingCacheExtent',
      what:
          'Pixels of cache the sliver may fill, starting at cacheOrigin. '
          'Always at least remainingPaintExtent.',
      why:
          'Lazy slivers build children that are about to become visible. '
          'The cache window is larger than the paint window so those '
          'children exist before they are painted.',
      ifChanged:
          'A larger cache extent makes lists build more off-screen items. '
          'Content in the cache but outside remainingPaintExtent is laid '
          'out and not painted.',
      scrolling:
          'Tracks remainingPaintExtent plus the viewport\'s cache region. '
          'Changes as earlier slivers consume cache space.',
    ),
    ProtocolExplanation(
      name: 'cacheOrigin',
      what:
          'Where the cache window starts relative to scrollOffset. Always '
          'zero or negative, and never less than −scrollOffset.',
      why:
          'When a sliver is partially scrolled, some of its already-passed '
          'content still sits in the leading cache region. cacheOrigin '
          'tells the sliver how far before scrollOffset it must still '
          'provide children.',
      ifChanged:
          'A more negative cacheOrigin asks the sliver to keep earlier '
          'content alive. Zero means the cache starts at the first visible '
          'pixel.',
      scrolling:
          'Becomes negative once the sliver has scrolled and the leading '
          'cache region still covers part of it. Clamped so a sliver is '
          'never asked for content before its own zero.',
    ),
  ];

  static ProtocolExplanation byName(String name) {
    return all.firstWhere((explanation) => explanation.name == name);
  }
}

/// Explanations for the [SliverGeometry] fields the inspector shows.
abstract final class GeometryExplanations {
  static const List<ProtocolExplanation> all = <ProtocolExplanation>[
    ProtocolExplanation(
      name: 'scrollExtent',
      what:
          'The total main-axis length of this sliver\'s scrollable content. '
          'The sum of every sliver\'s scrollExtent becomes the viewport\'s '
          'max scroll extent, plus the viewport size.',
      why:
          'The viewport cannot know how far the user may scroll until each '
          'sliver reports how much content it owns.',
      ifChanged:
          'A larger scrollExtent lengthens the scrollable. It does not by '
          'itself change how much is painted this frame.',
      scrolling:
          'Usually constant while scrolling. Persistent headers may change '
          'it as they collapse.',
    ),
    ProtocolExplanation(
      name: 'paintExtent',
      what:
          'How many pixels of the viewport this sliver paints on this '
          'frame. Never greater than remainingPaintExtent.',
      why:
          'The viewport paints each sliver into a window. paintExtent is '
          'the size of that window for this sliver.',
      ifChanged:
          'A smaller paintExtent clips more of the sliver. Zero means the '
          'sliver is not visible, even if it still has scrollExtent.',
      scrolling:
          'Shrinks as the sliver scrolls off. For a flowing sliver it '
          'equals the still-visible remainder, capped by remainingPaintExtent.',
    ),
    ProtocolExplanation(
      name: 'layoutExtent',
      what:
          'How far this sliver pushes the next sliver along the main axis. '
          'Defaults to paintExtent when omitted.',
      why:
          'Layout space and painted space are allowed to differ. The next '
          'sliver\'s remainingPaintExtent is reduced by this value, not by '
          'paintExtent.',
      ifChanged:
          'If layoutExtent falls while paintExtent stays high, later '
          'slivers slide under this one — the pinned-header effect.',
      scrolling:
          'For flowing slivers it tracks paintExtent. For a pinned sliver '
          'it falls toward zero as scrollOffset grows, then stays zero.',
    ),
    ProtocolExplanation(
      name: 'maxPaintExtent',
      what:
          'The paintExtent this sliver would report if remainingPaintExtent '
          'were unbounded. For a box sliver this is the child\'s size.',
      why:
          'The viewport uses maxPaintExtent to estimate whether the sliver '
          'could fill the window and to compute scroll metrics.',
      ifChanged:
          'Growing the sliver\'s content grows maxPaintExtent even while '
          'paintExtent stays capped by the viewport.',
      scrolling: 'Usually constant while scrolling.',
    ),
    ProtocolExplanation(
      name: 'maxScrollObstructionExtent',
      what:
          'How much of the viewport this sliver can permanently cover, as '
          'a pinned header does. Zero for slivers that scroll away.',
      why:
          'ensureVisible and similar APIs must not place content under a '
          'pinned obstruction. This field is that reserved strip.',
      ifChanged:
          'A pinned header reports its pinned height here. A flowing list '
          'reports zero, because scrolling can uncover whatever it paints.',
      scrolling:
          'Constant for a fixed pinned header. Zero throughout for flowing '
          'slivers.',
    ),
    ProtocolExplanation(
      name: 'hitTestExtent',
      what:
          'The main-axis range that receives pointer events. Defaults to '
          'paintExtent.',
      why:
          'Painting and hit testing can disagree. A sliver might paint a '
          'shadow outside the region that should accept taps.',
      ifChanged:
          'A smaller hitTestExtent lets taps fall through to whatever is '
          'behind. A larger one can steal hits from the next sliver.',
      scrolling: 'Tracks paintExtent for ordinary slivers.',
    ),
    ProtocolExplanation(
      name: 'cacheExtent',
      what:
          'How much of the cache window this sliver actually filled. Used '
          'to advance remainingCacheExtent for the next sliver.',
      why:
          'The cache, like paint, is a shared budget. Each sliver reports '
          'how much of that budget it consumed.',
      ifChanged:
          'A lazy list that builds more children reports a larger '
          'cacheExtent, leaving less cache for later slivers.',
      scrolling:
          'Changes as the sliver enters or leaves the cache region, which '
          'is larger than the visible viewport.',
    ),
    ProtocolExplanation(
      name: 'paintOrigin',
      what:
          'Offset from the sliver\'s layout origin to where painting '
          'starts. Usually zero; equal to overlap for many pinned slivers.',
      why:
          'A sliver may need to paint above or below the place layout '
          'reserved for it, for example under a pinned header.',
      ifChanged:
          'A non-zero paintOrigin shifts the painted band without moving '
          'later slivers, which still follow layoutExtent.',
      scrolling:
          'Becomes non-zero when overlap is non-zero, typically while a '
          'preceding pinned header covers this sliver.',
    ),
    ProtocolExplanation(
      name: 'hasVisualOverflow',
      what:
          'Whether the sliver paints outside the region implied by its '
          'layout, or has content clipped by the viewport.',
      why:
          'The viewport uses this as a hint that clip and compositing may '
          'be required. It does not change layout.',
      ifChanged:
          'True when a flowing sliver is taller than the remaining window '
          'or has already scrolled. Pinned headers report true.',
      scrolling:
          'Becomes true as soon as scrollOffset leaves zero or the sliver '
          'is taller than remainingPaintExtent.',
    ),
  ];

  static ProtocolExplanation byName(String name) {
    return all.firstWhere((explanation) => explanation.name == name);
  }
}
