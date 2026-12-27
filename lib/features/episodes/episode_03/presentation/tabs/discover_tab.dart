import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_theme.dart';
import '../widgets/category_filter_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/section_header.dart';

/// Discover: a filterable list with its own pinned header.
class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key, required this.onOpen});

  final ValueChanged<DiscoveryItem> onOpen;

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  static const String _storageId = 'lumen-discover-category';

  String _category = DiscoveryCatalog.allCategories;

  // TabBarView disposes this tab when it leaves the screen. The filter goes
  // to PageStorage, next to the scroll offset. Keeping the tab alive instead
  // would leave its scroll view attached to NestedScrollView's inner
  // controller, and it would then move whenever another tab scrolls.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Object? stored = PageStorage.of(context)
        .readState(context, identifier: _storageId);
    if (stored is String) {
      _category = stored;
    }
  }

  void _select(String category) {
    PageStorage.of(context)
        .writeState(context, category, identifier: _storageId);
    setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) {
    final double gutter = DiscoveryLayout.gutterOf(context);
    final List<DiscoveryItem> places = DiscoveryCatalog.placesIn(_category);

    return CustomScrollView(
      key: const PageStorageKey<String>('lumen-discover'),
      slivers: <Widget>[
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: CategoryFilterHeader(
            selected: _category,
            onSelected: _select,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 0),
            child: SectionHeader(
              title: 'Open tonight',
              detail: '${places.length} places',
            ),
          ),
        ),
        if (places.isEmpty)
          SliverToBoxAdapter(
            child: DiscoveryEmptyState(
              icon: Icons.nightlight_round,
              title: 'No $_category places yet',
              message: 'New places are added every Friday.',
            ),
          )
        else
          // A list that can grow belongs in a SliverList, which builds only
          // the visible rows. SliverToBoxAdapter lays out its whole child.
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            sliver: SliverList.separated(
              itemCount: places.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) =>
                  ItemCard(item: places[index], onOpen: widget.onOpen),
            ),
          ),
        SliverToBoxAdapter(
          child: SizedBox(height: DiscoveryLayout.bottomInsetOf(context)),
        ),
      ],
    );
  }
}
