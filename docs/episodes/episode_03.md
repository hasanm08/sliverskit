# Episode 03 — Build a Fancy Scrolling UI with NestedScrollView & SliverToBoxAdapter

Fancy UI, simple widgets, powerful scrolling architecture.

Lumen is a discovery dashboard with a collapsing header, pinned tabs and
three independently scrolling tabs. It contains no custom `RenderSliver`:
everything is a stock sliver or an ordinary Flutter widget.

```sh
flutter run -t examples/episode_03/main.dart
```

It also opens from the SliversKit episode explorer.

## Architecture

```
NestedScrollView
├── headerSliverBuilder                     outer scroll position
│   └── SliverOverlapAbsorber               records the pinned height
│       └── SliverAppBar (pinned)
│           ├── flexibleSpace               greeting, avatar, background
│           └── bottom: PinnedTabBar        TabBar
└── body: TabBarView                        inner scroll position
    ├── OverviewTab  → CustomScrollView
    │   ├── SliverOverlapInjector           gives the pinned height back
    │   ├── SliverToBoxAdapter              FeaturedHero
    │   ├── SliverToBoxAdapter              StatisticsSection
    │   ├── SliverToBoxAdapter              CollectionSection (horizontal)
    │   ├── SliverToBoxAdapter              RecommendationSection
    │   └── SliverToBoxAdapter              ActivityOverviewSection
    ├── DiscoverTab  → CustomScrollView
    │   ├── SliverOverlapInjector
    │   ├── SliverPersistentHeader (pinned) category filter
    │   ├── SliverToBoxAdapter              section title
    │   └── SliverList                      places
    └── ActivityTab  → CustomScrollView
        ├── SliverOverlapInjector
        └── SliverToBoxAdapter × 2          weekly goal, timeline
```

```
lib/features/episodes/episode_03/
  episode_03_page.dart    NestedScrollView, absorber, TabController
  data/                   models and static mock catalog
  theme/                  palette, text styles, shared spacing
  presentation/
    tabs/                 one CustomScrollView per tab
    widgets/              app bar, tab bar, sections, cards, sheets
```

The brief suggested a standalone `features/discovery/` app. The code stays
under `episode_NN/` like the rest of the series (ADR 0001), and
`examples/episode_03` provides the standalone app.

## How the scrolling works

### NestedScrollView coordinates two positions

One drag moves two scroll positions. Scrolling up, the outer position
collapses the header first and the remainder goes to the inner position.
Scrolling down, the inner position returns to its top first, then the
header expands.

The inner scroll views take part because they pick up the
`PrimaryScrollController` that `NestedScrollView` provides. That is why no
tab sets a `controller`.

### SliverAppBar collapses by layout

`SliverAppBar` builds a pinned `SliverPersistentHeader`. No animation
controller is involved: the header is laid out at a new height for each
scroll offset. `DiscoveryAppBar` reads that height from
`FlexibleSpaceBarSettings`, turns it into a progress from 0 to 1, and
derives every opacity and offset from it.

### SliverToBoxAdapter bridges two layout protocols

A viewport accepts only slivers, while `Column`, `Row` and `Container` are
boxes. `SliverToBoxAdapter` lays out one box child and reports its height as
scroll extent. The sections do not know that they live in a sliver.

The adapter lays out its **whole** child, visible or not. That suits a
handful of sections. The Discover list can grow, so it uses `SliverList`,
which builds only the visible rows.

### The overlap problem

A pinned header keeps painting after its layout extent has reached zero.
The body therefore slides up **behind** the collapsed app bar.

| Without handling | With absorber and injector |
| --- | --- |
| The first items of each tab are hidden behind the toolbar and tabs. | Content starts exactly at the bottom edge of the tabs. |

1. `SliverOverlapAbsorber` wraps the app bar and subtracts its pinned height
   from its own scroll and layout extents. It stores that height in a
   `SliverOverlapAbsorberHandle`.
2. `SliverOverlapInjector`, first in every tab, reads the handle and adds
   the same height back inside the inner viewport.

The injector also passes the height on as `overlap`. A pinned header paints
below any overlap it receives, so the Discover filter stops under the tab
bar without any extra code.

## Implementation decisions

- **The hero scrolls inside Overview, not in the outer header.** The brief
  placed it between the app bar and a separate pinned tab header. Stock
  slivers cannot do that correctly:
  - Slivers after the absorber start underneath the app bar.
  - Absorbing only the tabs leaves the toolbar height unrecorded. Tab
    content is then hidden by `kToolbarHeight` plus the status bar.
  - A `SliverMainAxisGroup` around all three does not report
    `maxScrollObstructionExtent`, so the absorber records zero (checked
    against Flutter 3.50.0).

  With the tabs in `SliverAppBar.bottom` there is one pinned sliver and one
  recorded height. The test `a second pinned header is not covered by one
  absorber` demonstrates the failure.
- **Scroll physics are left to the platform.** Outer and inner views resolve
  to the same physics, bouncing on iOS and clamping on Android.
- **Scroll offsets and the filter live in `PageStorage`.** Each tab has its
  own `PageStorageKey`.
- **Artwork is painted locally**, behind a `RepaintBoundary`. There are no
  image files and no network requests.
- **One gutter value** (`DiscoveryLayout.gutterOf`) handles display cutouts
  and centers content on wide screens.

## Pitfalls

- **Placing slivers after the absorber.** They start behind the app bar. The
  absorber must wrap the last header sliver.
- **Giving a tab its own `ScrollController`.** It detaches from
  `NestedScrollView` and the header stops collapsing.
- **`AutomaticKeepAliveClientMixin` in a tab.** An off-screen tab that stays
  alive stays attached to the shared inner controller, so it scrolls along
  with the visible tab. Store state in `PageStorage` instead.
- **A horizontal list without its own `PageStorageKey`.** Inside a keyed tab
  it shares the tab's storage slot, and returning to the tab restores the
  vertical offset as a horizontal one.
- **Fixing layout errors with `shrinkWrap: true`.** It builds every child and
  hides the missing scroll coordination. Use a `Column` for short content
  and a `SliverList` for long content.
- **Looking up the handle with the page's context.** The lookup needs a
  context below `NestedScrollView`, such as the one passed to
  `headerSliverBuilder` or a tab's `build`.
- **A tab can reopen mid-content under an expanded header.** Offsets are per
  tab but the header is shared. This is how `NestedScrollView` behaves.

## Tests

`test/features/episode_03_page_test.dart` compares pixel positions rather
than only checking that widgets exist. It covers the header at rest, during
the collapse and collapsed, tab switching, offset restoration, the pinned
filter, and layouts from 320 px to 1440 px with text scaled up to 2x.
