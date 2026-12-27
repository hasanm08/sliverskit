import 'package:material_ui/material_ui.dart';

import '../../data/discovery_models.dart';
import '../../theme/discovery_theme.dart';
import '../widgets/activity_overview_section.dart';
import '../widgets/collection_section.dart';
import '../widgets/featured_hero.dart';
import '../widgets/recommendation_section.dart';
import '../widgets/statistics_section.dart';

/// Overview: the dashboard, built only from ordinary widgets.
class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.onOpen});

  final ValueChanged<DiscoveryItem> onOpen;

  @override
  Widget build(BuildContext context) {
    // No controller: the scroll view must pick up the PrimaryScrollController
    // that NestedScrollView provides, or the header stops collapsing.
    return CustomScrollView(
      key: const PageStorageKey<String>('lumen-overview'),
      slivers: <Widget>[
        // This viewport starts behind the pinned app bar. The injector adds
        // back the height the absorber recorded, so the hero starts below it.
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        // A viewport only accepts slivers. Each adapter wraps one box widget
        // and reports that box's height as its scroll extent.
        SliverToBoxAdapter(child: FeaturedHero(onOpen: onOpen)),
        const SliverToBoxAdapter(child: StatisticsSection()),
        SliverToBoxAdapter(child: CollectionSection(onOpen: onOpen)),
        SliverToBoxAdapter(child: RecommendationSection(onOpen: onOpen)),
        const SliverToBoxAdapter(child: ActivityOverviewSection()),
        SliverToBoxAdapter(
          child: SizedBox(height: DiscoveryLayout.bottomInsetOf(context)),
        ),
      ],
    );
  }
}
