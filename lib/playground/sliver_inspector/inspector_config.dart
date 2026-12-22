import 'package:flutter/widgets.dart';

/// The slivers of the inspector's demo viewport that can be probed.
enum ProbeTarget {
  header('Header', 'SliverAppBar'),
  intro('Intro', 'SliverToBoxAdapter'),
  list('List', 'SliverFixedExtentList'),
  grid('Grid', 'SliverPadding > SliverGrid'),
  footer('Footer', 'SliverToBoxAdapter');

  const ProbeTarget(this.label, this.sliverType);

  final String label;

  /// The widget the probe wraps, shown next to the readout.
  final String sliverType;
}

/// How the demo viewport's header reacts to scrolling.
enum HeaderMode {
  scrolls('Scrolls'),
  pinned('Pinned'),
  floating('Floating');

  const HeaderMode(this.label);

  final String label;
}

/// Scroll physics choices offered by the inspector.
enum PhysicsMode {
  clamping('Clamping'),
  bouncing('Bouncing');

  const PhysicsMode(this.label);

  final String label;

  /// The physics for this mode. Always scrollable, so overscroll behavior
  /// stays observable even when the content fits the viewport.
  ScrollPhysics get physics => switch (this) {
    PhysicsMode.clamping => const ClampingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    PhysicsMode.bouncing => const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
  };
}

/// User-adjustable parameters of the demo viewport.
@immutable
class InspectorConfig {
  const InspectorConfig({
    this.headerMode = HeaderMode.pinned,
    this.physicsMode = PhysicsMode.clamping,
    this.listItemCount = 20,
    this.showGrid = true,
  }) : assert(listItemCount >= 0);

  static const int minListItems = 0;
  static const int maxListItems = 60;

  final HeaderMode headerMode;
  final PhysicsMode physicsMode;
  final int listItemCount;
  final bool showGrid;

  /// The probe targets present in the viewport for this configuration.
  List<ProbeTarget> get availableTargets => <ProbeTarget>[
    for (final ProbeTarget target in ProbeTarget.values)
      if (target != ProbeTarget.grid || showGrid) target,
  ];

  InspectorConfig copyWith({
    HeaderMode? headerMode,
    PhysicsMode? physicsMode,
    int? listItemCount,
    bool? showGrid,
  }) {
    return InspectorConfig(
      headerMode: headerMode ?? this.headerMode,
      physicsMode: physicsMode ?? this.physicsMode,
      listItemCount: listItemCount ?? this.listItemCount,
      showGrid: showGrid ?? this.showGrid,
    );
  }
}
