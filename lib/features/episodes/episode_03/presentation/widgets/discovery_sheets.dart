import 'package:material_ui/material_ui.dart';

import '../../data/discovery_catalog.dart';
import '../../data/discovery_models.dart';
import '../../theme/discovery_colors.dart';
import 'artwork.dart';
import 'empty_state.dart';

/// Search, notification and detail sheets.
abstract final class DiscoverySheets {
  static Future<void> showSearch(BuildContext context) async {
    final DiscoveryItem? picked = await _show<DiscoveryItem>(
      context,
      const _SearchSheet(),
    );
    if (picked != null && context.mounted) {
      await showDetail(context, picked);
    }
  }

  static Future<void> showNotices(BuildContext context) =>
      _show<void>(context, const _NoticeSheet());

  static Future<void> showDetail(BuildContext context, DiscoveryItem item) =>
      _show<void>(context, _DetailSheet(item));

  static Future<T?> _show<T>(BuildContext context, Widget sheet) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: DiscoveryColors.surface,
      builder: (BuildContext context) => sheet,
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet(this.item);

  final DiscoveryItem item;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        28 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: DiscoveryArtwork(item.artwork),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            item.category,
            style: text.labelMedium?.copyWith(color: DiscoveryColors.accent),
          ),
          const SizedBox(height: 4),
          Text(item.title.replaceAll('\n', ' '), style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(item.description, style: text.bodyMedium),
          const SizedBox(height: 12),
          Text(item.meta, style: text.titleSmall),
        ],
      ),
    );
  }
}

class _SearchSheet extends StatefulWidget {
  const _SearchSheet();

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: Theme.of(context).textTheme.titleSmall,
                decoration: const InputDecoration(
                  hintText: 'Search places and collections',
                  fillColor: DiscoveryColors.elevated,
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (String value) => setState(() => _query = value),
              ),
            ),
            Expanded(child: _SearchResults(query: _query)),
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<DiscoveryItem> results = DiscoveryCatalog.search(query);

    if (results.isEmpty) {
      final bool idle = query.trim().isEmpty;
      return SingleChildScrollView(
        child: DiscoveryEmptyState(
          icon: idle ? Icons.travel_explore_rounded : Icons.search_off_rounded,
          title: idle ? 'Where to tonight?' : 'No matches',
          message: idle
              ? 'Try harbor, dining, or Paper House.'
              : 'Nothing here matches “${query.trim()}”.',
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: results.length,
      itemBuilder: (BuildContext context, int index) {
        final DiscoveryItem item = results[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: ArtworkThumbnail(item.artwork, size: 48),
          title: Text(item.title, style: text.titleSmall),
          subtitle: Text(
            '${item.category} · ${item.meta}',
            style: text.bodySmall,
          ),
          onTap: () => Navigator.of(context).pop(item),
        );
      },
    );
  }
}

class _NoticeSheet extends StatelessWidget {
  const _NoticeSheet();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: 20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('Notifications', style: text.titleLarge),
          ),
          for (final DiscoveryNotice notice in DiscoveryCatalog.notices)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(notice.title, style: text.titleSmall),
              subtitle: Text(notice.body, style: text.bodySmall),
              trailing: Text(notice.timeLabel, style: text.labelMedium),
            ),
        ],
      ),
    );
  }
}
