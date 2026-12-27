import 'episode.dart';

/// The ten episodes of the series, in order.
///
/// This is the single source of truth for the home dashboard, the episode
/// explorer and the progress indicators. Update an episode's
/// [Episode.status] here when its implementation lands.
abstract final class EpisodeCatalog {
  static const List<Episode> episodes = <Episode>[
    Episode(
      number: 1,
      title:
          'Stop Using ListView for Everything — Understanding Flutter Slivers',
      shortTitle: 'Understanding Slivers',
      description:
          'What a sliver is, why Flutter scrolls with them, and how several '
          'slivers share one viewport and one scroll position.',
      objectives: <String>[
        'Explain what ListView builds under the hood.',
        'Compose SliverAppBar, SliverList, SliverGrid and box content in one '
            'CustomScrollView.',
        'Describe how the viewport lays out only what is near the screen.',
      ],
      difficulty: EpisodeDifficulty.intermediate,
      phase: 2,
      status: EpisodeStatus.inProgress,
      topics: <String>[
        'ListView',
        'CustomScrollView',
        'SliverAppBar',
        'SliverToBoxAdapter',
        'SliverList',
        'SliverGrid',
        'SliverPadding',
        'lazy construction',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'ListView is a CustomScrollView with one sliver',
          body:
              'ListView extends BoxScrollView, which builds a single '
              'SliverList (wrapped in SliverPadding) and hands it to the same '
              'Scrollable and Viewport that CustomScrollView uses. Slivers '
              'are not an alternative to ListView; they are what it is made '
              'of.',
        ),
        ArchitectureNote(
          heading: 'One viewport, one scroll offset',
          body:
              'Every sliver in a CustomScrollView is laid out by the same '
              'RenderViewport against the same ViewportOffset. That shared '
              'offset is why an app bar, a grid and a list can scroll as one '
              'surface without nested scrollables.',
        ),
      ],
    ),
    Episode(
      number: 2,
      title: 'Flutter Sliver Constraints & Geometry Explained Visually',
      shortTitle: 'Constraints & Geometry',
      description:
          'The sliver layout protocol: the SliverConstraints a viewport '
          'passes down and the SliverGeometry each sliver reports back.',
      objectives: <String>[
        'Read every field of SliverConstraints while scrolling.',
        'Distinguish scrollExtent, paintExtent and layoutExtent.',
        'Predict how geometry changes as a sliver enters and leaves the '
            'viewport.',
      ],
      difficulty: EpisodeDifficulty.advanced,
      phase: 2,
      status: EpisodeStatus.complete,
      topics: <String>[
        'SliverConstraints',
        'SliverGeometry',
        'scrollOffset',
        'precedingScrollExtent',
        'remainingPaintExtent',
        'paintExtent',
        'layoutExtent',
        'maxPaintExtent',
        'hitTestExtent',
        'inspector',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'Constraints go down, geometry comes up',
          body:
              'Box layout passes BoxConstraints down and a Size up. Sliver '
              'layout passes SliverConstraints down, describing where the '
              'sliver sits relative to the visible window, and receives a '
              'SliverGeometry describing how much it scrolls, paints and '
              'pushes the next sliver.',
        ),
        ArchitectureNote(
          heading: 'Three extents, three jobs',
          body:
              'scrollExtent is how much scrollable content the sliver has. '
              'paintExtent is how much of the viewport it draws on this '
              'frame. layoutExtent is how far the next sliver is displaced. '
              'A pinned header is the classic case where they differ.',
        ),
      ],
    ),
    Episode(
      number: 3,
      title: 'Build a Fancy Scrolling UI with NestedScrollView & SliverToBoxAdapter',
      shortTitle: 'Nested Discovery UI',
      description:
          'A premium discovery dashboard that composes NestedScrollView, '
          'SliverAppBar, pinned tabs and ordinary widgets without a custom '
          'RenderSliver.',
      objectives: <String>[
        'Coordinate an outer header and inner tab lists with NestedScrollView.',
        'Place ordinary widgets in a scroll view with SliverToBoxAdapter.',
        'Keep pinned headers from covering tab content with overlap absorber '
            'and injector.',
      ],
      difficulty: EpisodeDifficulty.advanced,
      phase: 2,
      status: EpisodeStatus.complete,
      topics: <String>[
        'NestedScrollView',
        'SliverAppBar',
        'SliverToBoxAdapter',
        'SliverOverlapAbsorber',
        'SliverOverlapInjector',
        'SliverPersistentHeader',
        'TabBar',
        'TabBarView',
        'pinned',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'Two scroll positions, one gesture',
          body:
              'NestedScrollView owns an outer position for the header and an '
              'inner position for the body. Dragging first moves the outer '
              'header; once the header is collapsed, the inner tab list '
              'scrolls. NestedScrollView keeps those positions in sync so a '
              'fling on the inner list can re-expand the app bar.',
        ),
        ArchitectureNote(
          heading: 'Pinned headers overlap the inner body',
          body:
              'A pinned sliver reports a layout extent that falls to zero '
              'while it keeps painting. The inner viewport therefore slides '
              'under the collapsed app bar and the tab bar. '
              'SliverOverlapAbsorber records that obstruction and '
              'SliverOverlapInjector inserts the matching gap at the top of '
              'each tab.',
        ),
      ],
    ),
    Episode(
      number: 4,
      title: 'CustomScrollView: Combining Complex Scrolling Experiences',
      shortTitle: 'CustomScrollView Mastery',
      description:
          'A production-style feed: sections, carousels, sticky headers and '
          'mixed lists and grids in a single scrollable.',
      objectives: <String>[
        'Structure a feed as a flat list of slivers.',
        'Embed horizontal carousels without breaking vertical scrolling.',
        'Add and remove sections dynamically while preserving scroll state.',
      ],
      difficulty: EpisodeDifficulty.advanced,
      phase: 2,
      topics: <String>[
        'CustomScrollView',
        'SliverMainAxisGroup',
        'sticky headers',
        'carousel',
        'feed',
        'dynamic content',
        'SliverList',
        'SliverGrid',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'Flat slivers instead of nested scrollables',
          body:
              'A vertical ListView inside another vertical scrollable needs '
              'shrinkWrap, which lays out every child eagerly. Expressing '
              'each section as slivers of one viewport keeps child '
              'construction lazy across the whole feed.',
        ),
      ],
    ),
    Episode(
      number: 5,
      title: 'Beyond Collapsing Toolbars — Master SliverPersistentHeader',
      shortTitle: 'SliverPersistentHeader',
      description:
          'Custom header delegates for sticky filters, animated section '
          'headers and headers whose extents change at runtime.',
      objectives: <String>[
        'Write a SliverPersistentHeaderDelegate with correct shouldRebuild.',
        'Change minExtent and maxExtent dynamically.',
        'Build a categorized discovery screen with sticky filters.',
      ],
      difficulty: EpisodeDifficulty.advanced,
      phase: 2,
      topics: <String>[
        'SliverPersistentHeader',
        'SliverPersistentHeaderDelegate',
        'minExtent',
        'maxExtent',
        'pinned',
        'floating',
        'sticky filters',
        'PinnedHeaderSliver',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'The delegate is a contract about extents',
          body:
              'A persistent header is laid out between minExtent and '
              'maxExtent. The delegate promises those bounds up front, and '
              'the render object computes shrinkOffset and overlapsContent '
              'from the sliver constraints before asking the delegate to '
              'build.',
        ),
      ],
    ),
    Episode(
      number: 6,
      title: 'Building a Pinterest-Style Feed with Flutter Slivers',
      shortTitle: 'Masonry Feed',
      description:
          'Masonry layout with variable card heights, infinite loading and '
          'honest loading and error states.',
      objectives: <String>[
        'Explain why SliverGrid cannot produce a masonry layout.',
        'Evaluate built-in, custom and package-based approaches.',
        'Implement paging with loading, error and end-of-feed states.',
      ],
      difficulty: EpisodeDifficulty.advanced,
      phase: 3,
      topics: <String>[
        'masonry',
        'staggered grid',
        'infinite scrolling',
        'lazy loading',
        'pagination',
        'error states',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'Why a grid delegate is not enough',
          body:
              'SliverGridLayout must answer "which children cover this '
              'scroll offset?" from the offset alone. In a masonry layout a '
              'tile\'s position depends on the measured heights of the tiles '
              'before it, so that question cannot be answered without '
              'laying those children out.',
        ),
      ],
    ),
    Episode(
      number: 7,
      title: 'Build Your Own Sliver with RenderSliver',
      shortTitle: 'Custom RenderSliver',
      description:
          'Implement the sliver protocol directly: layout, geometry, paint '
          'and hit testing in a RenderSliver subclass.',
      objectives: <String>[
        'Implement performLayout and produce a valid SliverGeometry.',
        'Position and paint a child from sliver constraints.',
        'Implement hit testing and test geometry at the boundaries.',
      ],
      difficulty: EpisodeDifficulty.expert,
      phase: 3,
      topics: <String>[
        'RenderSliver',
        'RenderObject',
        'performLayout',
        'hit testing',
        'paint',
        'SliverGeometry',
        'child management',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'A sliver is a render object with a different protocol',
          body:
              'RenderSliver and RenderBox are siblings under RenderObject. A '
              'sliver has no Size; it reports a SliverGeometry, positions '
              'children along the main axis, and is hit tested with main '
              'and cross axis positions instead of an Offset.',
        ),
      ],
    ),
    Episode(
      number: 8,
      title: 'Flutter Sliver Performance — Fix Jank in Complex Feeds',
      shortTitle: 'Performance Lab',
      description:
          'Reproducible benchmark scenarios for large feeds, with measured '
          'frame timings instead of assumed ones.',
      objectives: <String>[
        'Measure build and raster times with FrameTiming.',
        'Compare lazy and eager child construction on the same data.',
        'Find and remove unnecessary rebuilds in a feed.',
      ],
      difficulty: EpisodeDifficulty.expert,
      phase: 3,
      topics: <String>[
        'performance',
        'jank',
        'FrameTiming',
        'raster thread',
        'UI thread',
        'rebuilds',
        'benchmark',
        'cache extent',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'Laziness lives in the sliver, not the scroll view',
          body:
              'RenderSliverMultiBoxAdaptor asks its child manager to create '
              'children only for the visible range plus the cache extent, '
              'and garbage-collects the rest at the end of layout. Anything '
              'that forces eager layout gives that up.',
        ),
      ],
    ),
    Episode(
      number: 9,
      title: 'Build a Custom SliverGrid Layout',
      shortTitle: 'Custom SliverGrid',
      description:
          'Custom SliverGridDelegate and SliverGridLayout implementations '
          'that position tiles in ways the built-in delegates cannot.',
      objectives: <String>[
        'Implement SliverGridDelegate.getLayout for responsive columns.',
        'Write a SliverGridLayout that maps scroll offsets to child indices.',
        'Position tiles with SliverGridGeometry.',
      ],
      difficulty: EpisodeDifficulty.expert,
      phase: 3,
      topics: <String>[
        'SliverGrid',
        'SliverGridDelegate',
        'SliverGridLayout',
        'SliverGridGeometry',
        'responsive grid',
        'tile positioning',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'A grid layout is a pure function of the index',
          body:
              'SliverGridDelegate.getLayout turns SliverConstraints into a '
              'SliverGridLayout. That layout maps a child index to a '
              'SliverGridGeometry and a scroll offset to an index range, '
              'which lets RenderSliverGrid build only the visible tiles.',
        ),
      ],
    ),
    Episode(
      number: 10,
      title: 'Build Advanced Scroll-Driven Experiences with Slivers',
      shortTitle: 'Scroll-Driven Animations',
      description:
          'Parallax, progressive transitions and animated headers driven '
          'directly by scroll position, combined in a final showcase.',
      objectives: <String>[
        'Derive animation progress from sliver constraints.',
        'Build parallax and scroll-linked opacity and scale effects.',
        'Combine the techniques of the series in one showcase.',
      ],
      difficulty: EpisodeDifficulty.expert,
      phase: 4,
      topics: <String>[
        'scroll-driven animation',
        'parallax',
        'opacity',
        'scale',
        'CustomPainter',
        'animated header',
        'showcase',
      ],
      architectureNotes: <ArchitectureNote>[
        ArchitectureNote(
          heading: 'Scroll position is the animation clock',
          body:
              'A scroll-driven effect needs no AnimationController. The '
              'progress value comes from layout (sliver constraints) or '
              'from the scroll position, so the effect stays in lockstep '
              'with the user\'s finger.',
        ),
      ],
    ),
  ];

  /// The episode with the given [number], or null when there is none.
  static Episode? byNumber(int number) {
    if (number < 1 || number > episodes.length) {
      return null;
    }
    return episodes[number - 1];
  }

  /// Episodes matching [query], in series order. See [Episode.matches].
  static List<Episode> search(String query) {
    return episodes.where((episode) => episode.matches(query)).toList();
  }

  /// Number of episodes whose implementation is complete.
  static int get completedCount => episodes
      .where((episode) => episode.status == EpisodeStatus.complete)
      .length;

  /// Fraction of the series that is implemented, from 0 to 1.
  static double get progress => completedCount / episodes.length;
}
