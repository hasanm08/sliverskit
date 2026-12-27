# SliversKit

**Understand the viewport. Master the slivers. Build beyond ListView.**

SliversKit is an engineering laboratory for Flutter's scrolling architecture
and the companion codebase for the 10-episode FlowForge series
*Flutter Slivers: Beyond ListView*
([youtube.com/@FlowForge08](https://www.youtube.com/@FlowForge08)).

It is an interactive app, a set of reusable sliver components, and a tested
reference for how `Viewport`, `SliverConstraints` and `SliverGeometry`
actually behave.

> **Status: Phase 2 in progress.** The app shell, episode explorer, Sliver
> Inspector, Architecture Explorer and shared components are implemented
> and tested. Episode 02 (Constraints & Geometry) and Episode 03 (Nested
> Discovery UI) are implemented; see the [roadmap](docs/ROADMAP.md).

## Screenshots

| Home dashboard | Sliver Inspector |
| --- | --- |
| ![Home dashboard](docs/screenshots/home.png) | ![Sliver Inspector](docs/screenshots/sliver_inspector.png) |

| Architecture Explorer | Episode explorer |
| --- | --- |
| ![Architecture Explorer](docs/screenshots/architecture_explorer.png) | ![Episode explorer](docs/screenshots/episode_explorer.png) |

Screenshots are rendered from the widget tree in the test harness at
1280×900 with the Roboto font.

## Features

Available now:

- **Home dashboard** — series progress and a searchable episode catalog,
  itself built as one `CustomScrollView` (pinned app bar, pinned search
  header, lazy list).
- **Episode explorer** — objectives, difficulty, architecture notes and
  source references for each of the ten episodes.
- **Sliver Inspector** — a configurable scroll view (header mode, physics,
  item count) with a live readout of any sliver's constraints and geometry.
- **Architecture Explorer** — the pipeline from `CustomScrollView` to
  `RenderSliver`, with an interactive viewport and cache-region diagram.
- **`SliverProbe`** — a reusable `RenderProxySliver` that observes the layout
  protocol of any sliver without affecting it.
- **Episode 02 laboratory** — a live demonstration of the sliver layout
  protocol. The viewport sends `SliverConstraints`; a custom `RenderSliver`
  returns `SliverGeometry`. Inspectors, a mixed `CustomScrollView` and
  three experiments make `scrollOffset`, `paintExtent` and `layoutExtent`
  observable. See [docs/episodes/episode_02.md](docs/episodes/episode_02.md).
- **Episode 03 discovery dashboard** — Lumen, a NestedScrollView product
  surface. A collapsing `SliverAppBar` with pinned tabs, three
  independently scrolling tabs built from ordinary widgets in
  `SliverToBoxAdapter`, and overlap handled by absorber and injector. See
  [docs/episodes/episode_03.md](docs/episodes/episode_03.md).

Unimplemented episodes say so. Nothing in the app pretends to be
implemented when it is not.

## Requirements

| Tool | Version |
| --- | --- |
| Flutter | 3.50.0 (stable) or newer |
| Dart | 3.14.0 or newer |

Material widgets come from
[`package:material_ui`](https://pub.dev/packages/material_ui), not
`package:flutter/material.dart`, which is deprecated since Flutter 3.47.
This and other version-specific notes are recorded in
[docs/architecture/environment.md](docs/architecture/environment.md).

## Installation

```sh
git clone https://github.com/hasanm08/sliverskit.git
cd sliverskit
flutter pub get
flutter run
```

The app runs on Android, iOS, web, macOS, Windows and Linux. It has no
runtime dependencies beyond the Flutter SDK and `material_ui`.

## Running examples

Every demonstration is reachable from the home dashboard. Each episode will
also ship a standalone entry point under `examples/` when it is implemented:

```sh
flutter run -t examples/episode_02/main.dart
flutter run -t examples/episode_03/main.dart
```

## Architecture

```
lib/
  app/            App widget, router, theme
  core/           Constants, pure utilities, generic widgets
  shared/
    models/       Episode model and catalog (single source of truth)
    slivers/      Reusable sliver widgets and render objects
    visualizations/  Diagrams and readouts for sliver data
  features/
    home/         Dashboard
    episodes/     Episode explorer and per-episode implementations
      episode_02/ Episode 02 laboratory: protocol, inspectors, experiments
      episode_03/ Episode 03 discovery dashboard: NestedScrollView and overlap
    architecture/ Architecture Explorer
  playground/     Interactive tools (Sliver Inspector)
test/             Mirrors lib/, plus rendering/ for render object tests
docs/             Architecture, decisions, episode notes, roadmap
```

Dependencies point one way: `features` and `playground` depend on `shared`
and `core`; `shared` depends on `core`; nothing depends on a feature. See
[docs/architecture/overview.md](docs/architecture/overview.md) for details
and [docs/decisions/](docs/decisions/) for the reasoning.

## Episode index

| # | Episode | Difficulty | Status |
| --- | --- | --- | --- |
| 01 | Stop Using ListView for Everything — Understanding Flutter Slivers | Intermediate | In progress |
| 02 | Flutter Sliver Constraints & Geometry Explained Visually | Advanced | Complete |
| 03 | Build a Fancy Scrolling UI with NestedScrollView & SliverToBoxAdapter | Advanced | Complete |
| 04 | CustomScrollView: Combining Complex Scrolling Experiences | Advanced | Planned |
| 05 | Beyond Collapsing Toolbars — Master SliverPersistentHeader | Advanced | Planned |
| 06 | Building a Pinterest-Style Feed with Flutter Slivers | Advanced | Planned |
| 07 | Build Your Own Sliver with RenderSliver | Expert | Planned |
| 08 | Flutter Sliver Performance — Fix Jank in Complex Feeds | Expert | Planned |
| 09 | Build a Custom SliverGrid Layout | Expert | Planned |
| 10 | Build Advanced Scroll-Driven Experiences with Slivers | Expert | Planned |

## Testing

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
```

CI runs the same three commands on every push and pull request. Notable
tests:

- `test/rendering/sliver_probe_test.dart` — the probe's transparency,
  boundary geometry, notification timing and controller lifecycle.
- `test/shared/viewport_schematic_test.dart` — checks the diagram's layout
  model against a real `RenderViewport` at ten scroll offsets.
- `test/rendering/protocol_geometry_test.dart` and
  `test/rendering/protocol_sliver_test.dart` — Episode 02 geometry at
  zero remaining paint extent, scrolled-out content, max paint extent,
  and the paint/layout split of a pinned sliver.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

The license has not been chosen yet. Until a `LICENSE` file is added, all
rights are reserved by the author.
