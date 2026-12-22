# Environment and version assumptions

Recorded on 2026-12-07. Re-verify when upgrading Flutter.

| Component | Version |
| --- | --- |
| Flutter | 3.50.0, stable channel (framework revision `ab2912035e`) |
| Dart | 3.14.0 |
| material_ui | 1.12.0 |
| flutter_lints | 6.x |

## Assumptions that depend on these versions

Each item was confirmed by reading the installed framework or package
source, not from memory or older documentation.

- **Material lives in `package:material_ui`.** `package:flutter/material.dart`
  is annotated `@Deprecated` ("deprecated after v3.47.0-0.0.pre"). All code
  imports `package:material_ui/material_ui.dart`, which re-exports
  `package:flutter/widgets.dart`.
- **`ThemeData.appBarTheme` takes `AppBarThemeData`.** The parameter is typed
  `Object?` to accept the legacy `AppBarTheme` as well.
- **`cacheExtent` is deprecated on `ScrollView`** in favor of
  `scrollCacheExtent` (`ScrollCacheExtent.pixels(...)`). The default is still
  250 logical pixels (`RenderAbstractViewport.defaultCacheExtent`).
- **Paint order is configurable.** `RenderViewportBase.childrenInPaintOrder`
  switches on `SliverPaintOrder`; the default `firstIsTop` paints earlier
  slivers above later ones.
- **`PinnedHeaderSliver`, `SliverResizingHeader`, `SliverFloatingHeader`,
  `SliverMainAxisGroup` and `SliverCrossAxisGroup`** exist in
  `package:flutter/widgets.dart`.
- **`RenderProxySliver.performLayout` asserts a non-null child.**
  `RenderSliverProbe` overrides it and reports `SliverGeometry.zero` when it
  has no child.
- **`SliverGeometry` does not override `==`.** `SliverSnapshot.sameLayoutAs`
  compares fields individually.
- **`RenderObject.debugNeedsLayout` is debug-only** and must not be read in
  release code.
- **Dart language features used:** private named initializing formals
  (`required this._controller`), switch expressions, `abstract final class`.

## Test environment notes

- Widget tests use the default 800×600 surface unless they call
  `setSurfaceSize`.
- Finders skip slivers that are below the fold (`skipOffstage`), even
  though the widgets are mounted. Tests either enlarge the surface or pass
  `skipOffstage: false`.
- `WidgetTester.drag` performs the whole drag before a frame runs, so layout
  sees `ScrollDirection.idle`. Tests of floating headers move the pointer in
  steps with a pump between each.
