import 'package:material_ui/material_ui.dart';

import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';
import 'artwork.dart';
import 'pressable_card.dart';

/// Rich content row: artwork, copy, metadata and an open action.
///
/// Shared by the recommendations and the Discover tab.
class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.item, required this.onOpen});

  final DiscoveryItem item;
  final ValueChanged<DiscoveryItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return PressableCard(
      onTap: () => onOpen(item),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            ArtworkThumbnail(item.artwork, size: 92),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(
                      color: DiscoveryColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: DiscoveryColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
