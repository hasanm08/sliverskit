# Episode 02 — Sliver Constraints & Geometry

Constraints go in. Geometry comes out.

This episode is a laboratory for the sliver layout protocol. It does not
simulate layout. Every number on screen is read from a real
`SliverConstraints` / `SliverGeometry` pair produced by a viewport.

## The protocol

Box layout is a one-axis conversation about size: the parent passes
`BoxConstraints` down and the child returns a `Size`. A sliver has no
`Size`. It is laid out along a **main axis** (the scroll direction) and a
**cross axis**. The viewport tells the sliver where it sits relative to
the visible window; the sliver answers with how it participates in
scrolling, painting and the placement of the next sliver.

```
Viewport  →  SliverConstraints  →  Sliver  →  SliverGeometry  →  Viewport
```

`CustomScrollView` builds a `Viewport`. `RenderViewport` walks its sliver
children and, for each one:

1. Computes `SliverConstraints` from the scroll offset, the layout space
   already consumed, and the remaining paint and cache windows.
2. Calls `child.layout(constraints)`.
3. Reads `child.geometry` and uses it to place the next sliver.

The widget layer (`SliverList`, `ProtocolSliver`) is only a configuration.
The conversation happens on the render object (`RenderSliver`).

## SliverConstraints is not BoxConstraints

`BoxConstraints` answers “how small and how large may this box be?”.
`SliverConstraints` answers “where is this sliver in the scrollable, and
how much of the window is left?”.

Important fields:

| Field | Role |
| --- | --- |
| `scrollOffset` | How far this sliver has passed the leading edge |
| `precedingScrollExtent` | Scrollable length of earlier slivers |
| `overlap` | Pixels covered by a preceding pinned sliver |
| `remainingPaintExtent` | Paint budget still available |
| `crossAxisExtent` | Tight size on the cross axis |
| `axisDirection` / `crossAxisDirection` | Main and cross axes |
| `viewportMainAxisExtent` | Size of the window along the main axis |
| `remainingCacheExtent` / `cacheOrigin` | The larger cache window |

`scrollOffset` of a sliver is not the viewport’s `pixels`. It is
`max(0, pixels − precedingScrollExtent)` for a forward-growing sliver.

## SliverGeometry

| Field | Role |
| --- | --- |
| `scrollExtent` | Total scrollable length of this sliver |
| `paintExtent` | Pixels painted this frame |
| `layoutExtent` | How far the next sliver is displaced |
| `maxPaintExtent` | Paint extent if the window were unbounded |
| `maxScrollObstructionExtent` | Permanent obstruction, as with pinning |
| `hitTestExtent` | Main-axis range that receives pointers |
| `cacheExtent` | Cache budget consumed |
| `paintOrigin` | Where painting starts relative to layout |
| `hasVisualOverflow` | Whether painting exceeds the layout region |

Three extents do three jobs:

- `scrollExtent` decides how far the user can scroll.
- `paintExtent` decides what is drawn this frame.
- `layoutExtent` decides where the next sliver starts.

They coincide for a flowing list. They separate for a pinned header:
`paintExtent` stays at the header height while `layoutExtent` falls to
zero, so later slivers slide underneath.

## Custom RenderSliver

`ProtocolSliver` is a leaf `RenderSliver`. Its `performLayout`:

1. Reads `constraints`.
2. Calls `ProtocolGeometry.compute`, which uses the same paint and cache
   window arithmetic as `RenderSliver.calculatePaintOffset` and
   `calculateCacheOffset`.
3. Assigns `geometry`.
4. Records the pair on `ProtocolRecorder` for the inspectors.

Flowing mode matches `RenderSliverToBoxAdapter`. Pinned mode matches
`PinnedHeaderSliver` in Flutter 3.50.

The painter clips to `paintExtent`, so the cap imposed by
`remainingPaintExtent` is visible. Hit testing accepts points inside
`hitTestExtent`.

Recording happens during layout. `ProtocolRecorder` notifies listeners
after the frame, the same timing as `SliverProbe`.

## Laboratory layout

The demo page places two scrollables side by side on a wide window and
stacked on a narrow one: the `CustomScrollView` under study, and the
inspector list. They are never nested on the same axis.

The mixed laboratory viewport contains a `SliverAppBar`, the protocol
sliver, a `SliverGrid` and a `SliverList`. Header, grid and list are
wrapped in `SliverProbe`. The protocol sliver records its own snapshot.

Three experiments isolate one field at a time:

1. **Scroll offset** — scrolling changes which slice of the protocol
   sliver is visible.
2. **Paint extent** — growing a preceding sliver reduces
   `remainingPaintExtent` and therefore `paintExtent`.
3. **Layout extent** — pinned mode keeps `paintExtent` while
   `layoutExtent` collapses, and the next sliver moves up.

## Source

- `lib/features/episodes/episode_02/`
- `test/rendering/protocol_geometry_test.dart`
- `test/rendering/protocol_sliver_test.dart`
- `test/features/episode_02_page_test.dart`
