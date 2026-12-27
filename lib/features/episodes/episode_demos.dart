import 'package:flutter/widgets.dart';

import 'episode_01/episode_01_page.dart';
import 'episode_02/episode_02_page.dart';
import 'episode_03/episode_03_page.dart';

/// Registry of the live demonstration for each implemented episode.
///
/// An episode's demo is registered here when its implementation lands. The
/// explorer shows an explicit "not implemented yet" state for episodes
/// without an entry instead of a placeholder screen.
abstract final class EpisodeDemos {
  static final Map<int, WidgetBuilder> _builders = <int, WidgetBuilder>{
    1: (context) => const Episode01Page(),
    2: (context) => const Episode02Page(),
    3: (context) => const Episode03Page(),
  };

  /// The demo builder for episode [number], or null when the episode has
  /// not been implemented.
  static WidgetBuilder? of(int number) => _builders[number];
}
