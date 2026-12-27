# Architecture overview

## Layers

```
app  ─────────────►  features, playground
                          │
                          ▼
                       shared  (models, slivers, visualizations)
                          │
                          ▼
                        core   (constants, utilities, widgets)
```

- `core/` knows nothing about slivers or episodes: formatting, layout
  constants and generic widgets (`Panel`, `Tag`, `SectionLabel`).
- `shared/` holds what more than one feature needs: the episode catalog,
  reusable sliver render objects, and visualizations of sliver data.
- `features/` and `playground/` are screens. A feature never imports another
  feature; cross-feature navigation goes through route names in
  `app/router/app_router.dart`.
- `app/` wires the theme and router together.

`core/widgets` and `shared/models/episode_presentation.dart` read colors
from `app/theme`. The theme is treated as a leaf with no dependencies of its
own.

## State

There is no global state and no state management package. Each screen is a
`StatefulWidget` that owns its controllers:

| Owner | Owns | Disposed in |
| --- | --- | --- |
| `_HomePageState` | `TextEditingController` | `dispose` |
| `_SliverInspectorPageState` | `ScrollController`, five `SliverProbeController`s, `ValueNotifier<ScrollMetrics?>` | `dispose` |

Child widgets receive controllers through their constructors and never
dispose them.

## Navigation

`AppRouter.onGenerateRoute` maps four route shapes: `/`, `/playground`,
`/architecture` and `/episode/<n>`. Unknown names and out-of-range episode
numbers render a not-found page.

## Episodes

`EpisodeCatalog.episodes` is the single source of truth for the dashboard,
the explorer, search and progress. `EpisodeDemos` maps an episode number to
its demo builder. An episode with no entry shows "Not implemented yet", so
the UI cannot claim more than the code delivers. Episode 03 lives in
`features/episodes/episode_03/` and is launched like every other demo.

## Reusable components

### SliverProbe

`SliverProbe` wraps any sliver in a `RenderSliverProbe`, a
`RenderProxySliver` that:

1. forwards its `SliverConstraints` to the child unchanged,
2. adopts the child's `SliverGeometry` unchanged,
3. records both as a `SliverSnapshot` on a `SliverProbeController`.

Because (1) and (2) are identities, the probe does not affect layout, paint
or hit testing; `test/rendering/sliver_probe_test.dart` verifies this.

The snapshot is recorded during layout, when widgets may not be marked
dirty. The controller therefore notifies listeners in a post-frame callback,
at most once per frame and only if the snapshot changed. A readout driven by
it is one frame behind the sliver it describes.

```dart
final probe = SliverProbeController(); // dispose it in State.dispose

CustomScrollView(
  slivers: [
    SliverProbe(controller: probe, sliver: SliverList.builder(...)),
  ],
);

ValueListenableBuilder<SliverSnapshot?>(
  valueListenable: probe,
  builder: (context, snapshot, _) => snapshot == null
      ? const SizedBox()
      : SliverSnapshotView(snapshot: snapshot),
);
```

### Visualizations

- `SliverSnapshotView` — extent bar plus every constraint and geometry
  value.
- `ViewportExtentBar` — maps `paintExtent` and `layoutExtent` onto a bar
  representing the viewport. The mapping is exposed as static functions on
  `ViewportExtentPainter` and unit tested.
- `ViewportSchematicDiagram` — a slider-driven diagram backed by
  `layoutSchematic`, a pure function reproducing the viewport arithmetic for
  non-pinned box slivers. A widget test compares it against a real
  `RenderViewport`.

## Scrolling rules followed by the app

- Each page is one vertical `CustomScrollView`; page chrome is a
  `SliverAppBar` in that viewport, not a separate `AppBar` over a list.
- The only nested scrollable is the featured strip, which is horizontal
  inside a vertical viewport.
- Episode 03 is the coordinated exception: `NestedScrollView` owns an
  outer app bar position and an inner tab position. Inner lists inherit
  the nested controller and use `SliverOverlapInjector`. They do not set
  their own `ScrollController` and they do not use `shrinkWrap`.
- The Sliver Inspector and the Episode 02 laboratory place their two
  scrollables side by side (or stacked), never one inside the other.
- Page width is computed once per layout with a `LayoutBuilder` outside the
  scroll view. A `SliverLayoutBuilder` would rebuild on every scroll offset
  change, since the offset is part of `SliverConstraints`.
