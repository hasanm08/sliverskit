import 'package:material_ui/material_ui.dart';

import 'discovery_models.dart';

/// Static mock data for the Lumen dashboard.
///
/// The episode is about scrolling architecture, so the catalog stays local
/// and deterministic.
abstract final class DiscoveryCatalog {
  static const String greeting = 'Good evening, Maya';
  static const String greetingSubtitle = 'Twelve places are open late tonight.';
  static const String userInitials = 'MC';

  static const String heroBadge = 'Editor’s pick';
  static const String heroCta = 'Open the route';
  static const DiscoveryItem hero = DiscoveryItem(
    title: 'Coastal light,\nafter hours',
    category: 'Evening route',
    description:
        'A slow walk from the ferry house to the glass pavilion, with the '
        'last blue hour held in every window.',
    meta: '3.2 km · 50 min',
    artwork: ArtworkSpec(ArtworkScene.coast, 7),
  );

  static const List<DiscoveryMetric> metrics = <DiscoveryMetric>[
    DiscoveryMetric(
      label: 'Saved',
      value: '128',
      trend: '+6',
      icon: Icons.bookmark_rounded,
    ),
    DiscoveryMetric(
      label: 'Explored',
      value: '46',
      trend: '+3',
      icon: Icons.explore_rounded,
    ),
    DiscoveryMetric(
      label: 'Day streak',
      value: '12',
      trend: 'Best',
      icon: Icons.local_fire_department_rounded,
    ),
  ];

  static const List<DiscoveryItem> collections = <DiscoveryItem>[
    DiscoveryItem(
      title: 'Night forms',
      category: 'Architecture',
      description: 'Facades that only resolve after sunset.',
      meta: '14 places',
      artwork: ArtworkSpec(ArtworkScene.city, 11),
    ),
    DiscoveryItem(
      title: 'Quiet tables',
      category: 'Dining',
      description: 'Rooms built for conversation, not volume.',
      meta: '9 places',
      artwork: ArtworkSpec(ArtworkScene.dining, 22),
    ),
    DiscoveryItem(
      title: 'Studio hours',
      category: 'Culture',
      description: 'Open ateliers with work still on the wall.',
      meta: '11 places',
      artwork: ArtworkSpec(ArtworkScene.gallery, 33),
    ),
    DiscoveryItem(
      title: 'Harbor air',
      category: 'Outdoors',
      description: 'Piers, wind, and a longer horizon.',
      meta: '7 places',
      artwork: ArtworkSpec(ArtworkScene.coast, 44),
    ),
  ];

  static const List<DiscoveryItem> recommendations = <DiscoveryItem>[
    DiscoveryItem(
      title: 'Northline Pavilion',
      category: 'Architecture',
      description: 'A public room of glass, oak and low tide.',
      meta: 'Waterfront · 18 min away',
      artwork: ArtworkSpec(ArtworkScene.coast, 51),
    ),
    DiscoveryItem(
      title: 'The Kiln Room',
      category: 'Dining',
      description: 'Ceramics fired in view of the dining counter.',
      meta: '4.9 · Open until 23:00',
      artwork: ArtworkSpec(ArtworkScene.dining, 62),
    ),
    DiscoveryItem(
      title: 'Paper House',
      category: 'Culture',
      description: 'Independent bindery with a reading loft.',
      meta: 'Old Yard · Saved by 2.4k',
      artwork: ArtworkSpec(ArtworkScene.gallery, 73),
    ),
  ];

  static const List<DiscoveryItem> places = <DiscoveryItem>[
    DiscoveryItem(
      title: 'Ferry House',
      category: 'Architecture',
      description: 'A restored terminal with a lantern roof.',
      meta: 'Northline · 4.8',
      artwork: ArtworkSpec(ArtworkScene.city, 81),
    ),
    DiscoveryItem(
      title: 'Low Tide Baths',
      category: 'Outdoors',
      description: 'Sea pools that stay warm after dark.',
      meta: 'Harbor · 4.7',
      artwork: ArtworkSpec(ArtworkScene.coast, 82),
    ),
    DiscoveryItem(
      title: 'Amber Counter',
      category: 'Dining',
      description: 'Twelve seats around one open flame.',
      meta: 'Kiln District · 4.9',
      artwork: ArtworkSpec(ArtworkScene.dining, 83),
    ),
    DiscoveryItem(
      title: 'Linen Hall',
      category: 'Culture',
      description: 'Textile archive with late viewing on Fridays.',
      meta: 'Old Yard · 4.6',
      artwork: ArtworkSpec(ArtworkScene.gallery, 84),
    ),
    DiscoveryItem(
      title: 'Signal Roof',
      category: 'Architecture',
      description: 'The city grid, seen from the old mast.',
      meta: 'Northline · 4.8',
      artwork: ArtworkSpec(ArtworkScene.city, 85),
    ),
    DiscoveryItem(
      title: 'Moss Steps',
      category: 'Outdoors',
      description: 'A stair through the ravine, best after rain.',
      meta: 'Harbor · 4.5',
      artwork: ArtworkSpec(ArtworkScene.ridge, 86),
    ),
    DiscoveryItem(
      title: 'Salt & Cedar',
      category: 'Dining',
      description: 'Smoked fish, long tables, no reservations.',
      meta: 'Harbor · 4.7',
      artwork: ArtworkSpec(ArtworkScene.dining, 87),
    ),
    DiscoveryItem(
      title: 'High Meadow',
      category: 'Outdoors',
      description: 'The first ridge with a clear western view.',
      meta: 'Eastfold · 4.9',
      artwork: ArtworkSpec(ArtworkScene.ridge, 88),
    ),
    DiscoveryItem(
      title: 'Room Nine',
      category: 'Culture',
      description: 'One gallery, one work, changed every month.',
      meta: 'Old Yard · 4.8',
      artwork: ArtworkSpec(ArtworkScene.gallery, 89),
    ),
  ];

  static const String allCategories = 'All';

  /// `Wellness` has no places yet, which keeps the empty state reachable.
  static const List<String> categories = <String>[
    allCategories,
    'Architecture',
    'Dining',
    'Culture',
    'Outdoors',
    'Wellness',
  ];

  static const int weeklyGoal = 12;
  static const List<DailyRoutes> week = <DailyRoutes>[
    DailyRoutes('Mon', 1),
    DailyRoutes('Tue', 2),
    DailyRoutes('Wed', 1),
    DailyRoutes('Thu', 3),
    DailyRoutes('Fri', 2),
    DailyRoutes('Sat', 0),
    DailyRoutes('Sun', 0),
  ];

  static int get routesThisWeek =>
      week.fold(0, (int total, DailyRoutes day) => total + day.count);

  static const List<DiscoveryActivity> activity = <DiscoveryActivity>[
    DiscoveryActivity(
      title: 'Saved Harbor air',
      detail: 'Added to Weekend routes',
      timeLabel: '12m',
      icon: Icons.bookmark_rounded,
    ),
    DiscoveryActivity(
      title: 'Finished Paper House',
      detail: 'Stayed for 46 minutes',
      timeLabel: '2h',
      icon: Icons.check_rounded,
    ),
    DiscoveryActivity(
      title: 'Shared Northline Pavilion',
      detail: 'Sent the route to Ilya',
      timeLabel: '1d',
      icon: Icons.ios_share_rounded,
    ),
    DiscoveryActivity(
      title: 'Opened Night forms',
      detail: 'Browsed six facades',
      timeLabel: '2d',
      icon: Icons.visibility_rounded,
    ),
    DiscoveryActivity(
      title: 'Visited Amber Counter',
      detail: 'Dinner for two, seat nine',
      timeLabel: '3d',
      icon: Icons.place_rounded,
    ),
    DiscoveryActivity(
      title: 'Rated Linen Hall',
      detail: 'Five stars for the archive',
      timeLabel: '4d',
      icon: Icons.star_rounded,
    ),
    DiscoveryActivity(
      title: 'Set a weekly goal',
      detail: 'Twelve evening routes',
      timeLabel: '4d',
      icon: Icons.flag_rounded,
    ),
  ];

  static const List<DiscoveryNotice> notices = <DiscoveryNotice>[
    DiscoveryNotice(
      title: 'Late opening',
      body: 'Northline Pavilion stays lit until 22:30.',
      timeLabel: '8m',
    ),
    DiscoveryNotice(
      title: 'Route updated',
      body: 'Harbor air now includes the west pier.',
      timeLabel: '1h',
    ),
    DiscoveryNotice(
      title: 'Studio hours',
      body: 'Three ateliers opened their Friday list.',
      timeLabel: '3h',
    ),
  ];

  /// Places in [category], or every place for [allCategories].
  static List<DiscoveryItem> placesIn(String category) => <DiscoveryItem>[
    for (final DiscoveryItem place in places)
      if (category == allCategories || place.category == category) place,
  ];

  /// Case-insensitive search over titles, categories and supporting facts.
  static List<DiscoveryItem> search(String query) {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return const <DiscoveryItem>[];
    }
    return <DiscoveryItem>[
      for (final DiscoveryItem item in <DiscoveryItem>[
        ...collections,
        ...recommendations,
        ...places,
      ])
        if ('${item.title} ${item.category} ${item.meta}'
            .toLowerCase()
            .contains(needle))
          item,
    ];
  }
}
