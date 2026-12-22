import 'package:flutter/foundation.dart';

/// One layer of the scrolling pipeline, from widget to render object.
@immutable
class PipelineStage {
  const PipelineStage({
    required this.name,
    required this.layer,
    required this.role,
  });

  final String name;

  /// Which tree the stage lives in, for example `Widget`.
  final String layer;
  final String role;
}

/// A named value of the sliver protocol with a one-line meaning.
@immutable
class ProtocolField {
  const ProtocolField(this.name, this.meaning);

  final String name;
  final String meaning;
}

/// Text content of the Architecture Explorer.
///
/// Statements here were checked against the framework source of the Flutter
/// version recorded in `docs/architecture/environment.md`.
abstract final class ArchitectureContent {
  static const List<PipelineStage> pipeline = <PipelineStage>[
    PipelineStage(
      name: 'CustomScrollView',
      layer: 'Widget',
      role:
          'A ScrollView subclass. Its only job is to supply the list of '
          'slivers; ScrollView.build wires up everything below.',
    ),
    PipelineStage(
      name: 'Scrollable',
      layer: 'Widget + State',
      role:
          'Owns the ScrollPosition, recognizes drag gestures, applies '
          'ScrollPhysics and exposes the position as a ViewportOffset.',
    ),
    PipelineStage(
      name: 'Viewport',
      layer: 'Widget → RenderViewport',
      role:
          'The window onto the content. RenderViewport listens to the '
          'offset and lays out its sliver children whenever it changes.',
    ),
    PipelineStage(
      name: 'Slivers',
      layer: 'RenderSliver',
      role:
          'Each receives SliverConstraints and answers with a '
          'SliverGeometry. A sliver decides how much of itself to build, '
          'lay out and paint.',
    ),
    PipelineStage(
      name: 'Box children',
      layer: 'RenderBox',
      role:
          'Ordinary widgets. Slivers such as SliverList translate sliver '
          'constraints into BoxConstraints for the children they create.',
    ),
  ];

  static const List<ProtocolField> constraints = <ProtocolField>[
    ProtocolField(
      'scrollOffset',
      'How far the sliver\'s leading edge has scrolled past the leading '
          'edge of the viewport. Zero until the sliver reaches the top.',
    ),
    ProtocolField(
      'precedingScrollExtent',
      'Total scrollExtent of all slivers before this one.',
    ),
    ProtocolField(
      'remainingPaintExtent',
      'Viewport pixels not yet claimed by earlier slivers. Zero means the '
          'sliver is entirely below the fold.',
    ),
    ProtocolField(
      'overlap',
      'Pixels at the sliver\'s start already painted over by an earlier '
          'sliver, for example a pinned header.',
    ),
    ProtocolField(
      'remainingCacheExtent',
      'Like remainingPaintExtent, but including the cache regions. Lazy '
          'slivers build children to fill this, not just the visible area.',
    ),
    ProtocolField(
      'viewportMainAxisExtent',
      'The viewport\'s size along the scroll axis.',
    ),
  ];

  static const List<ProtocolField> geometry = <ProtocolField>[
    ProtocolField(
      'scrollExtent',
      'How much scrollable content the sliver contributes in total.',
    ),
    ProtocolField(
      'paintExtent',
      'Viewport pixels the sliver paints this frame. Must not exceed '
          'remainingPaintExtent.',
    ),
    ProtocolField(
      'layoutExtent',
      'How far the next sliver is pushed. Defaults to paintExtent; a '
          'pinned header reports less.',
    ),
    ProtocolField(
      'maxPaintExtent',
      'The most the sliver could paint given unlimited room. Used by '
          'shrink-wrapping viewports.',
    ),
    ProtocolField(
      'hitTestExtent',
      'Main-axis range that accepts pointer events. Defaults to '
          'paintExtent.',
    ),
    ProtocolField(
      'scrollOffsetCorrection',
      'A request to adjust the scroll offset and lay out again, used when '
          'an estimate turns out wrong.',
    ),
  ];

  static const List<String> layoutAndPaintFlow = <String>[
    'A drag changes ScrollPosition.pixels. RenderViewport listens to the '
        'offset and marks itself as needing layout.',
    'RenderViewport.performLayout walks its slivers in order. For each one '
        'it derives SliverConstraints from the offset and from the geometry '
        'of the slivers already laid out.',
    'Each sliver runs performLayout and assigns its SliverGeometry. The '
        'viewport subtracts layoutExtent from the remaining space and moves '
        'on.',
    'If a sliver returns a scrollOffsetCorrection, the viewport applies it '
        'and restarts the pass.',
    'The viewport reports the total content dimensions to the '
        'ScrollPosition, which fixes minScrollExtent and maxScrollExtent.',
    'Paint visits only slivers whose geometry is visible. By default the '
        'first sliver paints on top (SliverPaintOrder.firstIsTop), which is '
        'why pinned headers cover the content after them.',
  ];

  static const List<String> childLifecycle = <String>[
    'RenderSliverMultiBoxAdaptor (behind SliverList and SliverGrid) '
        'computes the target range from scrollOffset, cacheOrigin and '
        'remainingCacheExtent.',
    'For each missing index it asks its child manager to create a child. '
        'The element calls SliverChildDelegate.build during layout, so '
        'itemBuilder runs only for indices in range.',
    'Children are laid out one after another until the target range is '
        'filled or the delegate runs out of children.',
    'Garbage collection removes children that fell outside the range. '
        'Their elements are unmounted and their State is disposed.',
    'Children that request keep-alive are moved to a keep-alive bucket '
        'instead: detached from layout and paint, but with State intact.',
  ];
}
