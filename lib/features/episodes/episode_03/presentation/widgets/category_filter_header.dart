import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../theme/discovery_colors.dart';
import '../../theme/discovery_theme.dart';

/// A second pinned header, this time inside an inner scroll view.
///
/// SliverOverlapInjector passes the app bar's height down as overlap, and a
/// pinned header paints below any overlap it receives. That is why these
/// chips stop under the tab bar instead of sliding behind it.
class CategoryFilterHeader extends SliverPersistentHeaderDelegate {
  const CategoryFilterHeader({
    required this.selected,
    required this.onSelected,
  });

  static const double height = 64;

  final String selected;
  final ValueChanged<String> onSelected;

  // Equal extents: this header pins but never shrinks.
  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: DiscoveryColors.background,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: ListView.separated(
          key: const PageStorageKey<String>('lumen-categories'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
            horizontal: DiscoveryLayout.gutterOf(context),
            vertical: 8,
          ),
          itemCount: DiscoveryCatalog.categories.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(width: 8),
          itemBuilder: (BuildContext context, int index) {
            final String category = DiscoveryCatalog.categories[index];
            return _CategoryChip(
              label: category,
              selected: category == selected,
              onSelected: () => onSelected(category),
            );
          },
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(CategoryFilterHeader oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.onSelected != onSelected;
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: DiscoveryColors.surface,
      selectedColor: DiscoveryColors.accent,
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected
            ? DiscoveryColors.onAccent
            : DiscoveryColors.textPrimary,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
