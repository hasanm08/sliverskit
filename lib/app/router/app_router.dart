import 'package:material_ui/material_ui.dart';

import '../../features/architecture/architecture_page.dart';
import '../../features/episodes/episode_page.dart';
import '../../features/home/home_page.dart';
import '../../playground/sliver_inspector/sliver_inspector_page.dart';
import '../../shared/models/episode_catalog.dart';

/// Route names and route generation for the application.
///
/// The app has four destinations, so it uses the framework [Navigator] with
/// named routes rather than a routing package. Episode routes carry the
/// episode number in the path (`/episode/3`), which keeps them usable as web
/// URLs.
abstract final class AppRouter {
  static const String home = '/';
  static const String playground = '/playground';
  static const String architecture = '/architecture';
  static const String _episodePrefix = '/episode/';

  /// The route name of the episode with the given [number].
  static String episode(int number) => '$_episodePrefix$number';

  /// Extracts the episode number from [routeName], or returns null when the
  /// name is not a well-formed episode route.
  static int? episodeNumberOf(String? routeName) {
    if (routeName == null || !routeName.startsWith(_episodePrefix)) {
      return null;
    }
    return int.tryParse(routeName.substring(_episodePrefix.length));
  }

  static Route<void> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => _pageFor(settings.name),
    );
  }

  static Widget _pageFor(String? name) {
    switch (name) {
      case home:
        return const HomePage();
      case playground:
        return const SliverInspectorPage();
      case architecture:
        return const ArchitecturePage();
    }
    final int? number = episodeNumberOf(name);
    final episode = number == null ? null : EpisodeCatalog.byNumber(number);
    if (episode != null) {
      return EpisodePage(episode: episode);
    }
    return _UnknownRoutePage(name: name);
  }
}

class _UnknownRoutePage extends StatelessWidget {
  const _UnknownRoutePage({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text('No page is registered for "$name".')),
    );
  }
}
