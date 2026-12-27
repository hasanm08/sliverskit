import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/panel.dart';

/// A demonstration promoted on the dashboard.
@immutable
class FeaturedDemo {
  const FeaturedDemo({
    required this.title,
    required this.summary,
    required this.icon,
    required this.routeName,
  });

  final String title;
  final String summary;
  final IconData icon;
  final String routeName;
}

/// Demonstrations that are available in the current build.
const List<FeaturedDemo> featuredDemos = <FeaturedDemo>[
  FeaturedDemo(
    title: 'Sliver Inspector',
    summary:
        'Scroll a live viewport and watch each sliver\'s constraints and '
        'geometry change.',
    icon: Icons.troubleshoot_rounded,
    routeName: AppRouter.playground,
  ),
  FeaturedDemo(
    title: 'Architecture Explorer',
    summary:
        'From CustomScrollView to RenderSliver: how the viewport lays out, '
        'paints and recycles.',
    icon: Icons.account_tree_outlined,
    routeName: AppRouter.architecture,
  ),
  FeaturedDemo(
    title: 'Sliver Laboratory',
    summary:
        'Constraints go in, geometry comes out: the sliver layout protocol '
        'with live inspectors and three experiments.',
    icon: Icons.straighten_rounded,
    routeName: '/episode/2',
  ),
  FeaturedDemo(
    title: 'Lumen Discovery',
    summary:
        'A NestedScrollView dashboard: collapsing header, ordinary widgets '
        'in slivers, and pinned tabs over coordinated inner lists.',
    icon: Icons.auto_awesome_rounded,
    routeName: '/episode/3',
  ),
];

/// A horizontally scrolling strip of [FeaturedDemo] cards.
///
/// This is a horizontal scrollable nested in the dashboard's vertical
/// viewport. The axes differ, so the gesture arena resolves drags without
/// any coordination code.
class FeaturedStrip extends StatelessWidget {
  const FeaturedStrip({
    super.key,
    required this.demos,
    required this.horizontalInset,
  });

  final List<FeaturedDemo> demos;

  /// Leading and trailing padding, so cards align with the page content but
  /// can scroll edge to edge.
  final double horizontalInset;

  static const double cardWidth = 300;
  static const double height = 148;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalInset),
        itemCount: demos.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(
          width: cardWidth,
          child: _FeaturedCard(demo: demos[index]),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.demo});

  final FeaturedDemo demo;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Panel(
      onTap: () => Navigator.of(context).pushNamed(demo.routeName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(demo.icon, color: AppColors.accent, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  demo.title,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              demo.summary,
              style: text.bodyMedium,
              overflow: TextOverflow.fade,
            ),
          ),
        ],
      ),
    );
  }
}
