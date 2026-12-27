import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../theme/discovery_colors.dart';
import '../../theme/discovery_theme.dart';
import 'pinned_tab_bar.dart';

/// The collapsing header: greeting when expanded, title when collapsed.
///
/// [SliverAppBar] builds a pinned SliverPersistentHeader. The collapse is
/// layout, not a running animation: every visual change below is a function
/// of the header's current extent, so it follows the finger exactly.
class DiscoveryAppBar extends StatelessWidget {
  const DiscoveryAppBar({
    super.key,
    required this.tabController,
    required this.onSearch,
    required this.onNotices,
  });

  /// Extents exclude the status bar, which [SliverAppBar] adds itself.
  static const double expandedHeight = 236;
  static const double collapsedHeight = kToolbarHeight + PinnedTabBar.height;

  final TabController tabController;
  final VoidCallback onSearch;
  final VoidCallback onNotices;

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    final bool hasBackButton = ModalRoute.canPopOf(context) ?? false;
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: expandedHeight,
      backgroundColor: DiscoveryColors.background,
      foregroundColor: DiscoveryColors.textPrimary,
      titleSpacing: hasBackButton ? 0 : gutter,
      title: const _CollapsedTitle(),
      actions: <Widget>[
        IconButton(
          tooltip: 'Search',
          onPressed: onSearch,
          icon: const Icon(Icons.search_rounded),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: onNotices,
          icon: const Badge(
            smallSize: 8,
            backgroundColor: DiscoveryColors.accent,
            child: Icon(Icons.notifications_none_rounded),
          ),
        ),
        SizedBox(width: gutter - 12),
      ],
      flexibleSpace: const _ExpandedHeader(),
      bottom: PinnedTabBar(controller: tabController),
    );
  }
}

/// 0 when the header is fully expanded, 1 when it is fully collapsed.
///
/// [SliverAppBar] publishes its live extent through
/// [FlexibleSpaceBarSettings]. Depending on it rebuilds only the widgets
/// that ask, not the whole page.
double _collapseProgress(BuildContext context) {
  final FlexibleSpaceBarSettings settings = context
      .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
  final double range = settings.maxExtent - settings.minExtent;
  final double collapsed = settings.maxExtent - settings.currentExtent;
  return range <= 0 ? 1 : (collapsed / range).clamp(0.0, 1.0);
}

class _CollapsedTitle extends StatelessWidget {
  const _CollapsedTitle();

  @override
  Widget build(BuildContext context) {
    // Wait until the greeting is gone, so the two never read as one line.
    final double t = const Interval(
      0.65,
      1,
      curve: Curves.easeOut,
    ).transform(_collapseProgress(context));
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - t)),
        child: Text('Lumen', style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

class _ExpandedHeader extends StatelessWidget {
  const _ExpandedHeader();

  @override
  Widget build(BuildContext context) {
    final double progress = _collapseProgress(context);
    final double visible =
        1 - const Interval(0, 0.6, curve: Curves.easeOut).transform(progress);
    final double gutter = DiscoveryLayout.gutterOf(context);

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Opacity(
            opacity: 1 - progress,
            child: const RepaintBoundary(
              child: CustomPaint(painter: _HorizonPainter()),
            ),
          ),
          Positioned(
            left: gutter,
            right: gutter,
            bottom: PinnedTabBar.height + 20 + 24 * progress,
            child: Opacity(
              opacity: visible,
              // The header has a fixed height, so its text may only grow
              // as far as that height allows.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: const _Greeting(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'LUMEN',
                style: text.labelSmall?.copyWith(
                  color: DiscoveryColors.accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  DiscoveryCatalog.greeting,
                  style: text.headlineMedium,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DiscoveryCatalog.greetingSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        const _Avatar(),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[DiscoveryColors.accent, DiscoveryColors.secondary],
        ),
      ),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: DiscoveryColors.surface,
        child: Text(
          DiscoveryCatalog.userInitials,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
  }
}

/// Background decoration: a soft glow with orbit lines rising behind it.
class _HorizonPainter extends CustomPainter {
  const _HorizonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.86, size.height * 0.16);
    final double reach = math.max(size.height * 1.3, size.width * 0.55);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            DiscoveryColors.accent.withValues(alpha: 0.30),
            DiscoveryColors.secondary.withValues(alpha: 0.09),
            DiscoveryColors.background.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: center, radius: reach)),
    );
    for (int i = 1; i <= 5; i++) {
      canvas.drawCircle(
        center,
        reach * i / 6,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = DiscoveryColors.textPrimary.withValues(
            alpha: 0.075 - i * 0.011,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_HorizonPainter oldDelegate) => false;
}
