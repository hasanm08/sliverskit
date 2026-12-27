import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/discovery_models.dart';
import 'presentation/tabs/activity_tab.dart';
import 'presentation/tabs/discover_tab.dart';
import 'presentation/tabs/overview_tab.dart';
import 'presentation/widgets/discovery_app_bar.dart';
import 'presentation/widgets/discovery_sheets.dart';
import 'theme/discovery_theme.dart';

/// Episode 3: a discovery dashboard built from NestedScrollView.
///
/// Two scroll positions behave as one surface:
///
/// * the outer position collapses the app bar;
/// * the inner position scrolls the selected tab.
///
/// NestedScrollView gives a drag to the outer position until the header is
/// collapsed, and passes the rest to the inner one.
class Episode03Page extends StatelessWidget {
  const Episode03Page({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: DiscoveryTheme.from(Theme.of(context)),
      // Lets the dark page show through Android's navigation bar.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
        ),
        child: const _DiscoveryScaffold(),
      ),
    );
  }
}

class _DiscoveryScaffold extends StatefulWidget {
  const _DiscoveryScaffold();

  @override
  State<_DiscoveryScaffold> createState() => _DiscoveryScaffoldState();
}

class _DiscoveryScaffoldState extends State<_DiscoveryScaffold>
    with SingleTickerProviderStateMixin {
  // Shared by the TabBar in the outer header and the TabBarView in the body.
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _open(DiscoveryItem item) => DiscoverySheets.showDetail(context, item);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            // A pinned header keeps painting after its layout extent reaches
            // zero, so the body slides underneath it. The absorber records
            // that hidden height in a handle, and each tab reads it back with
            // a SliverOverlapInjector.
            //
            // The absorber must wrap the last header sliver: anything placed
            // after it would start underneath the app bar.
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: DiscoveryAppBar(
                tabController: _tabs,
                onSearch: () => DiscoverySheets.showSearch(this.context),
                onNotices: () => DiscoverySheets.showNotices(this.context),
              ),
            ),
          ];
        },
        // Each tab is its own CustomScrollView and attaches to the inner
        // position, so offsets are independent but the header is shared.
        body: TabBarView(
          controller: _tabs,
          children: <Widget>[
            OverviewTab(onOpen: _open),
            DiscoverTab(onOpen: _open),
            const ActivityTab(),
          ],
        ),
      ),
    );
  }
}
