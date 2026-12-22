import 'package:flutter/foundation.dart';

import '../../core/utilities/format.dart';

/// How demanding an episode is for an experienced Flutter developer.
enum EpisodeDifficulty {
  intermediate('Intermediate'),
  advanced('Advanced'),
  expert('Expert');

  const EpisodeDifficulty(this.label);

  final String label;
}

/// Implementation state of an episode inside this repository.
///
/// The status describes the code in the repository, not the publication
/// state of the video.
enum EpisodeStatus {
  planned('Planned'),
  inProgress('In progress'),
  complete('Complete');

  const EpisodeStatus(this.label);

  final String label;
}

/// A short architecture explanation attached to an episode.
@immutable
class ArchitectureNote {
  const ArchitectureNote({required this.heading, required this.body});

  final String heading;
  final String body;
}

/// One episode of the series and everything the explorer shows about it.
@immutable
class Episode {
  const Episode({
    required this.number,
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.objectives,
    required this.difficulty,
    required this.phase,
    required this.topics,
    required this.architectureNotes,
    this.status = EpisodeStatus.planned,
  }) : assert(number > 0);

  /// One-based position in the series.
  final int number;

  /// The full video title.
  final String title;

  /// A compact name for tiles and navigation.
  final String shortTitle;

  final String description;

  /// What a viewer should be able to do after the episode.
  final List<String> objectives;

  final EpisodeDifficulty difficulty;

  /// The development phase (1-4) in which the episode is implemented.
  final int phase;

  /// APIs and concepts covered; matched by the catalog search.
  final List<String> topics;

  final List<ArchitectureNote> architectureNotes;

  final EpisodeStatus status;

  /// The number padded to two digits, for example `03`.
  String get paddedNumber => formatEpisodeNumber(number);

  /// Repository-relative directory holding the episode's implementation.
  String get sourcePath => 'lib/features/episodes/episode_$paddedNumber/';

  /// Repository-relative path of the episode's technical notes.
  String get docsPath => 'docs/episodes/episode_$paddedNumber.md';

  /// Whether this episode matches the search [query].
  ///
  /// Matching is case-insensitive and requires every whitespace-separated
  /// term to appear in the number, titles, description or topics. An empty
  /// query matches everything.
  bool matches(String query) {
    final Iterable<String> terms = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty);
    if (terms.isEmpty) {
      return true;
    }
    final String haystack = <String>[
      'episode $paddedNumber',
      'ep$paddedNumber',
      title,
      shortTitle,
      description,
      difficulty.label,
      ...topics,
    ].join('\n').toLowerCase();
    return terms.every(haystack.contains);
  }
}
