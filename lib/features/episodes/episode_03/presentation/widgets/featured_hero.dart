import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';
import '../../theme/discovery_theme.dart';
import 'artwork.dart';
import 'pressable_card.dart';

/// The featured story. An ordinary box widget: it knows nothing about
/// slivers, and SliverToBoxAdapter is what places it in the scroll view.
class FeaturedHero extends StatelessWidget {
  const FeaturedHero({super.key, required this.onOpen});

  static const double minHeight = 372;

  final ValueChanged<DiscoveryItem> onOpen;

  @override
  Widget build(BuildContext context) {
    const DiscoveryItem hero = DiscoveryCatalog.hero;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DiscoveryLayout.gutterOf(context),
        20,
        DiscoveryLayout.gutterOf(context),
        0,
      ),
      child: PressableCard(
        radius: 28,
        onTap: () => onOpen(hero),
        // A minimum height, not a fixed one: large accessibility text makes
        // the card taller instead of overflowing it.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Stack(
            fit: StackFit.passthrough,
            children: <Widget>[
              Positioned.fill(
                child: _Parallax(
                  // The subject stays in the upper part, clear of the copy.
                  child: FractionallySizedBox(
                    alignment: Alignment.topCenter,
                    heightFactor: 0.78,
                    child: DiscoveryArtwork(hero.artwork),
                  ),
                ),
              ),
              const Positioned.fill(child: _Scrim()),
              const _HeroCopy(hero),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy(this.item);

  final DiscoveryItem item;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          const _Badge(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: 48),
              Text(item.title, style: text.headlineMedium),
              const SizedBox(height: 10),
              Text(
                item.description,
                style: text.bodyMedium?.copyWith(
                  color: const Color(0xFFCBD5E1),
                ),
              ),
              const SizedBox(height: 18),
              const _CallToAction(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Looks like a button, but the whole card is the tap target.
class _CallToAction extends StatelessWidget {
  const _CallToAction();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DiscoveryColors.accent,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text(
          DiscoveryCatalog.heroCta,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: DiscoveryColors.onAccent),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DiscoveryColors.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Text(
          DiscoveryCatalog.heroBadge,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: DiscoveryColors.textPrimary),
        ),
      ),
    );
  }
}

class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0x00141B23),
            Color(0xB3141B23),
            DiscoveryColors.surface,
          ],
          stops: <double>[0.32, 0.52, 0.76],
        ),
      ),
    );
  }
}

/// Moves [child] at a fraction of the scroll speed.
///
/// Only the transform changes per frame. The artwork itself is cached by
/// its RepaintBoundary, and nothing is rebuilt or laid out again.
class _Parallax extends StatelessWidget {
  const _Parallax({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ScrollPosition position = Scrollable.of(context).position;
    return AnimatedBuilder(
      animation: position,
      child: child,
      builder: (BuildContext context, Widget? child) {
        // Downward only, and slower than the scroll: the strip this
        // uncovers at the top is always already behind the app bar.
        final double pixels = position.hasPixels ? position.pixels : 0;
        return Transform.translate(
          offset: Offset(0, pixels.clamp(0.0, FeaturedHero.minHeight) * 0.25),
          child: child,
        );
      },
    );
  }
}
