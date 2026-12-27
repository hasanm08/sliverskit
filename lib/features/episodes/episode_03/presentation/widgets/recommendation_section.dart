import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_theme.dart';
import 'item_card.dart';
import 'section_header.dart';

/// Three recommendations in a Column.
///
/// The list is short and fixed, so a Column is simpler than a nested
/// ListView and needs no `shrinkWrap`.
class RecommendationSection extends StatelessWidget {
  const RecommendationSection({super.key, required this.onOpen});

  final ValueChanged<DiscoveryItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        DiscoveryLayout.sectionGap,
        gutter,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(title: 'Recommended for you'),
          for (final DiscoveryItem item in DiscoveryCatalog.recommendations)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ItemCard(item: item, onOpen: onOpen),
            ),
        ],
      ),
    );
  }
}
