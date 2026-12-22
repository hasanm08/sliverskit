import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../core/constants/layout.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/copyable_value.dart';
import '../../core/widgets/section_label.dart';
import '../../shared/models/episode.dart';
import '../../shared/models/episode_catalog.dart';
import 'widgets/episode_tile.dart';
import 'widgets/featured_strip.dart';
import 'widgets/home_hero.dart';
import 'widgets/progress_overview.dart';

/// The dashboard: introduction, series progress, featured demonstrations
/// and the searchable episode catalog.
///
/// The page is itself a single [CustomScrollView]: a pinned app bar, box
/// content, a horizontal strip, a pinned search header and a lazy list all
/// share one viewport.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    if (value != _query) {
      setState(() => _query = value);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final List<Episode> results = EpisodeCatalog.search(_query);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double inset = Layout.horizontalInset(constraints.maxWidth);
          final EdgeInsets sides = EdgeInsets.symmetric(horizontal: inset);
          return CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                pinned: true,
                titleSpacing: inset,
                automaticallyImplyLeading: false,
                title: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    BrandMark(size: 20),
                    SizedBox(width: 10),
                    Text(AppInfo.name),
                  ],
                ),
                actions: <Widget>[
                  IconButton(
                    tooltip: 'Sliver Inspector',
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRouter.playground),
                    icon: const Icon(Icons.troubleshoot_rounded),
                  ),
                  IconButton(
                    tooltip: 'Architecture Explorer',
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRouter.architecture),
                    icon: const Icon(Icons.account_tree_outlined),
                  ),
                  SizedBox(width: inset - 8),
                ],
              ),
              SliverPadding(
                padding: sides.copyWith(top: Layout.gap32),
                sliver: const SliverToBoxAdapter(child: HomeHero()),
              ),
              SliverPadding(
                padding: sides.copyWith(top: Layout.gap32),
                sliver: const SliverToBoxAdapter(
                  child: ProgressOverview(episodes: EpisodeCatalog.episodes),
                ),
              ),
              SliverPadding(
                padding: sides.copyWith(
                  top: Layout.gap32,
                  bottom: Layout.gap12,
                ),
                sliver: const SliverToBoxAdapter(
                  child: SectionLabel('Featured demonstrations'),
                ),
              ),
              SliverToBoxAdapter(
                child: FeaturedStrip(
                  demos: featuredDemos,
                  horizontalInset: inset,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: Layout.gap16)),
              PinnedHeaderSliver(
                child: _CatalogSearchHeader(
                  controller: _searchController,
                  padding: sides,
                  resultCount: results.length,
                  showClear: _query.isNotEmpty,
                  onChanged: _onQueryChanged,
                  onClear: _clearSearch,
                ),
              ),
              if (results.isEmpty)
                SliverPadding(
                  padding: sides,
                  sliver: SliverToBoxAdapter(
                    child: _EmptyResults(query: _query),
                  ),
                )
              else
                SliverPadding(
                  padding: sides,
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: Layout.gap12),
                    itemBuilder: (context, index) {
                      final Episode episode = results[index];
                      return EpisodeTile(
                        key: ValueKey<int>(episode.number),
                        episode: episode,
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRouter.episode(episode.number)),
                      );
                    },
                  ),
                ),
              SliverPadding(
                padding: sides.copyWith(
                  top: Layout.gap48,
                  bottom: Layout.gap48,
                ),
                sliver: const SliverToBoxAdapter(child: _Footer()),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CatalogSearchHeader extends StatelessWidget {
  const _CatalogSearchHeader({
    required this.controller,
    required this.padding,
    required this.resultCount,
    required this.showClear,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final EdgeInsets padding;
  final int resultCount;
  final bool showClear;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    // The header is opaque so list content scrolls underneath it cleanly.
    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: padding.copyWith(top: Layout.gap12, bottom: Layout.gap12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SectionLabel(
              'Episodes',
              trailing: Text(
                resultCount == 1 ? '1 result' : '$resultCount results',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            const SizedBox(height: Layout.gap8),
            TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search episodes, APIs and concepts',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: showClear
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Layout.gap48),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.textTertiary,
            size: 32,
          ),
          const SizedBox(height: Layout.gap12),
          Text('No episodes match "$query"', style: text.titleMedium),
          const SizedBox(height: Layout.gap4),
          Text(
            'Try an API name such as SliverGrid, or a concept such as '
            'pinned.',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Divider(),
        SizedBox(height: Layout.gap16),
        CopyableValue(label: 'Channel', value: AppInfo.channelUrl),
        CopyableValue(label: 'Source', value: AppInfo.repositoryUrl),
      ],
    );
  }
}
