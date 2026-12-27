import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_theme.dart';
import 'collection_card.dart';
import 'section_header.dart';

/// Horizontal collection strip.
///
/// A ListView inside a vertical scroll view is fine here because it scrolls
/// on the other axis. The gesture arena separates the two drags, so no
/// scroll coordination is needed.
class CollectionSection extends StatelessWidget {
  const CollectionSection({super.key, required this.onOpen});

  static const double _copyHeight = 124;

  final ValueChanged<DiscoveryItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: DiscoveryLayout.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: const SectionHeader(title: 'Featured collections'),
          ),
          SizedBox(
            // A horizontal list needs a bounded height. Only the copy grows
            // with the reader's text size.
            height:
                CollectionCard.artworkHeight +
                MediaQuery.textScalerOf(context).scale(_copyHeight),
            child: ListView.separated(
              // Its own key, or it would share the tab's storage slot and
              // restore the vertical offset as a horizontal one.
              key: const PageStorageKey<String>('lumen-collections'),
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: gutter),
              itemCount: DiscoveryCatalog.collections.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 12),
              itemBuilder: (BuildContext context, int index) => CollectionCard(
                collection: DiscoveryCatalog.collections[index],
                onOpen: onOpen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
