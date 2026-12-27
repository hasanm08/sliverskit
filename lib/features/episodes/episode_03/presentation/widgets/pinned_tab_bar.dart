import 'package:material_ui/material_ui.dart';

import '../../theme/discovery_colors.dart';
import '../../theme/discovery_theme.dart';

/// The tab strip that stays on screen when the app bar collapses.
///
/// It is a [PreferredSizeWidget] so it can sit in [SliverAppBar.bottom].
/// The app bar and the tabs then form a single pinned sliver, which is what
/// lets one SliverOverlapAbsorber record their combined height.
class PinnedTabBar extends StatelessWidget implements PreferredSizeWidget {
  const PinnedTabBar({super.key, required this.controller});

  static const double height = 48;

  final TabController controller;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DiscoveryColors.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: DiscoveryLayout.gutterOf(context) - 12,
        ),
        child: TabBar(
          controller: controller,
          labelStyle: text.titleSmall,
          labelColor: DiscoveryColors.textPrimary,
          unselectedLabelColor: DiscoveryColors.textSecondary,
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.label,
          indicatorAnimation: TabIndicatorAnimation.elastic,
          indicator: const UnderlineTabIndicator(
            borderSide: BorderSide(color: DiscoveryColors.accent, width: 3),
            borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
          ),
          tabs: const <Tab>[
            Tab(text: 'Overview'),
            Tab(text: 'Discover'),
            Tab(text: 'Activity'),
          ],
        ),
      ),
    );
  }
}
