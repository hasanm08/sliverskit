import 'package:flutter/widgets.dart';

/// The scenes the local artwork painter knows how to draw.
enum ArtworkScene { coast, city, dining, gallery, ridge }

/// Identifies one piece of artwork. The [seed] varies details within a
/// [scene], so the same value always paints the same picture.
@immutable
class ArtworkSpec {
  const ArtworkSpec(this.scene, this.seed);

  final ArtworkScene scene;
  final int seed;

  @override
  bool operator ==(Object other) =>
      other is ArtworkSpec && other.scene == scene && other.seed == seed;

  @override
  int get hashCode => Object.hash(scene, seed);
}

/// Anything in the catalog a person can open: a story, collection or place.
@immutable
class DiscoveryItem {
  const DiscoveryItem({
    required this.title,
    required this.category,
    required this.description,
    required this.meta,
    required this.artwork,
  });

  final String title;
  final String category;
  final String description;

  /// Short supporting facts, such as a neighborhood and rating.
  final String meta;
  final ArtworkSpec artwork;
}

/// A compact dashboard metric.
@immutable
class DiscoveryMetric {
  const DiscoveryMetric({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
  });

  final String label;
  final String value;
  final String trend;
  final IconData icon;
}

/// One row in the activity timeline.
@immutable
class DiscoveryActivity {
  const DiscoveryActivity({
    required this.title,
    required this.detail,
    required this.timeLabel,
    required this.icon,
  });

  final String title;
  final String detail;
  final String timeLabel;
  final IconData icon;
}

/// Routes completed on one day of the current week.
@immutable
class DailyRoutes {
  const DailyRoutes(this.day, this.count);

  final String day;
  final int count;
}

/// A notification shown from the app bar.
@immutable
class DiscoveryNotice {
  const DiscoveryNotice({
    required this.title,
    required this.body,
    required this.timeLabel,
  });

  final String title;
  final String body;
  final String timeLabel;
}
