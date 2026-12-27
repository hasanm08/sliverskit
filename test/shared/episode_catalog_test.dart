import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/shared/models/episode.dart';
import 'package:sliverskit/shared/models/episode_catalog.dart';

void main() {
  group('EpisodeCatalog', () {
    test('contains ten episodes numbered 1 to 10 in order', () {
      expect(
        EpisodeCatalog.episodes.map((episode) => episode.number),
        List<int>.generate(10, (index) => index + 1),
      );
    });

    test('every episode has objectives, topics and architecture notes', () {
      for (final Episode episode in EpisodeCatalog.episodes) {
        expect(episode.title, isNotEmpty, reason: 'ep ${episode.number}');
        expect(episode.objectives, isNotEmpty, reason: 'ep ${episode.number}');
        expect(episode.topics, isNotEmpty, reason: 'ep ${episode.number}');
        expect(
          episode.architectureNotes,
          isNotEmpty,
          reason: 'ep ${episode.number}',
        );
        expect(episode.phase, inInclusiveRange(2, 4));
      }
    });

    test('byNumber returns the episode or null when out of range', () {
      expect(EpisodeCatalog.byNumber(7)?.shortTitle, 'Custom RenderSliver');
      expect(EpisodeCatalog.byNumber(0), isNull);
      expect(EpisodeCatalog.byNumber(11), isNull);
      expect(EpisodeCatalog.byNumber(-1), isNull);
    });

    test('progress is the fraction of complete episodes', () {
      final int complete = EpisodeCatalog.episodes
          .where((episode) => episode.status == EpisodeStatus.complete)
          .length;
      expect(EpisodeCatalog.completedCount, complete);
      expect(EpisodeCatalog.progress, complete / 10);
    });
  });

  group('Episode', () {
    final Episode episode = EpisodeCatalog.byNumber(3)!;

    test('derives padded number and repository paths', () {
      expect(episode.paddedNumber, '03');
      expect(episode.sourcePath, 'lib/features/episodes/episode_03/');
      expect(episode.docsPath, 'docs/episodes/episode_03.md');
    });

    test('matches is case-insensitive across title and topics', () {
      expect(episode.matches('nestedscrollview'), isTrue);
      expect(episode.matches('OVERLAP'), isTrue);
      expect(episode.matches('masonry'), isFalse);
    });

    test('matches requires every term', () {
      expect(episode.matches('pinned overlap'), isTrue);
      expect(episode.matches('pinned masonry'), isFalse);
    });

    test('blank queries match everything', () {
      expect(episode.matches(''), isTrue);
      expect(episode.matches('   '), isTrue);
    });
  });

  group('EpisodeCatalog.search', () {
    test('returns all episodes for an empty query', () {
      expect(EpisodeCatalog.search(''), hasLength(10));
    });

    test('finds episodes by API name', () {
      expect(
        EpisodeCatalog.search('SliverGridDelegate').map((e) => e.number),
        <int>[9],
      );
    });

    test('finds an episode by number', () {
      expect(EpisodeCatalog.search('episode 07').map((e) => e.number), <int>[
        7,
      ]);
    });

    test('returns nothing for unknown terms', () {
      expect(EpisodeCatalog.search('zzzz-not-a-topic'), isEmpty);
    });
  });
}
