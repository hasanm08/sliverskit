import 'package:flutter/foundation.dart';

/// Which sliver the laboratory inspectors currently describe.
enum LabTarget {
  header('Header', 'SliverAppBar'),
  protocol('Protocol', 'ProtocolSliver'),
  grid('Grid', 'SliverGrid'),
  list('List', 'SliverList');

  const LabTarget(this.label, this.sliverType);

  final String label;
  final String sliverType;
}

/// How [ProtocolSliver] turns constraints into geometry.
///
/// Both modes read the same incoming [SliverConstraints]. They differ in
/// whether `layoutExtent` is allowed to fall below `paintExtent`.
enum ProtocolLayoutMode {
  /// A flowing sliver: paint and layout consume the same viewport space.
  ///
  /// This is the contract of `RenderSliverToBoxAdapter` and most list and
  /// grid slivers.
  flowing,

  /// A pinned sliver: painting continues after layout space is released.
  ///
  /// This is the contract of `PinnedHeaderSliver`. Subsequent slivers move
  /// up as `layoutExtent` shrinks, while this sliver keeps painting.
  pinned,
}

/// Which visual experiment, if any, is driving the laboratory viewport.
enum LabExperiment {
  /// The mixed viewport: app bar, protocol sliver, grid and list.
  laboratory,

  /// Experiment 1 — how `scrollOffset` selects the visible portion.
  scrollOffset,

  /// Experiment 2 — how `remainingPaintExtent` caps `paintExtent`.
  paintExtent,

  /// Experiment 3 — how `layoutExtent` displaces the next sliver.
  layoutExtent,
}

/// User-adjustable parameters of the Episode 02 laboratory.
@immutable
class LabConfig {
  const LabConfig({
    this.experiment = LabExperiment.laboratory,
    this.selected = LabTarget.protocol,
    this.headerPinned = true,
    this.protocolMode = ProtocolLayoutMode.flowing,
    this.protocolExtent = defaultProtocolExtent,
    this.precedingExtent = 80,
    this.listItemCount = 24,
  });

  static const double defaultProtocolExtent = 280;
  static const double minProtocolExtent = 120;
  static const double maxProtocolExtent = 480;
  static const double minPrecedingExtent = 0;
  static const double maxPrecedingExtent = 520;
  static const double headerExpandedHeight = 148;
  static const double pinnedProtocolExtent = 72;
  static const int minListItems = 8;
  static const int maxListItems = 40;

  final LabExperiment experiment;
  final LabTarget selected;
  final bool headerPinned;
  final ProtocolLayoutMode protocolMode;
  final double protocolExtent;
  final double precedingExtent;
  final int listItemCount;

  /// The natural main-axis size of the protocol sliver for this config.
  double get effectiveProtocolExtent => experiment == LabExperiment.layoutExtent
      ? pinnedProtocolExtent
      : protocolExtent;

  /// Probe targets that exist in the current viewport.
  List<LabTarget> get availableTargets => targetsFor(experiment);

  /// Probe targets present for [experiment].
  static List<LabTarget> targetsFor(LabExperiment experiment) {
    return switch (experiment) {
      LabExperiment.laboratory => LabTarget.values,
      LabExperiment.scrollOffset ||
      LabExperiment.paintExtent ||
      LabExperiment.layoutExtent => const <LabTarget>[LabTarget.protocol],
    };
  }

  LabConfig copyWith({
    LabExperiment? experiment,
    LabTarget? selected,
    bool? headerPinned,
    ProtocolLayoutMode? protocolMode,
    double? protocolExtent,
    double? precedingExtent,
    int? listItemCount,
  }) {
    final LabExperiment nextExperiment = experiment ?? this.experiment;
    LabTarget nextSelected = selected ?? this.selected;
    if (!targetsFor(nextExperiment).contains(nextSelected)) {
      nextSelected = LabTarget.protocol;
    }
    return LabConfig(
      experiment: nextExperiment,
      selected: nextSelected,
      headerPinned: headerPinned ?? this.headerPinned,
      protocolMode: protocolMode ?? this.protocolMode,
      protocolExtent: protocolExtent ?? this.protocolExtent,
      precedingExtent: precedingExtent ?? this.precedingExtent,
      listItemCount: listItemCount ?? this.listItemCount,
    );
  }
}
