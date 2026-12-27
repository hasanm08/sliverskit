# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Episode 03 discovery dashboard: NestedScrollView, collapsing
  SliverAppBar, SliverToBoxAdapter sections, pinned tabs, and overlap
  absorber/injector handling for inner tab lists.
- Episode notes in `docs/episodes/episode_03.md` and a standalone entry
  point at `examples/episode_03/main.dart`.
- Episode 02 laboratory: live `SliverConstraints` and `SliverGeometry`
  inspectors, a custom `RenderSliver`, and three visual experiments for
  scroll offset, paint extent and layout extent.
- `ProtocolSliver`, `ProtocolGeometry` and `ProtocolRecorder`.
- Episode notes in `docs/episodes/episode_02.md` and a standalone entry
  point at `examples/episode_02/main.dart`.

## [0.1.0] - 2026-12-07

Phase 1: foundation.

### Added

- Application shell: dark Material 3 theme, named-route navigation.
- Home dashboard with series progress, featured demonstrations and a
  searchable episode catalog.
- Episode explorer for all ten episodes, with an explicit state for
  episodes that are not implemented yet.
- Sliver Inspector playground with configurable header mode, scroll physics
  and content.
- Architecture Explorer with an interactive viewport and cache-region
  diagram.
- `SliverProbe`, `SliverProbeController` and `SliverSnapshot` for observing
  sliver constraints and geometry.
- `ViewportExtentBar`, `SliverSnapshotView` and `ViewportSchematicDiagram`
  visualizations.
- Unit, widget and render object tests; GitHub Actions CI.
- Architecture documentation, decision records and roadmap.
