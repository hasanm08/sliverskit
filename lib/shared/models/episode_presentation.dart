import 'dart:ui';

import '../../app/theme/app_colors.dart';
import 'episode.dart';

/// Presentation mapping for episode enums, kept out of the model so the
/// model stays free of UI concerns.
extension EpisodeStatusColor on EpisodeStatus {
  Color get color => switch (this) {
    EpisodeStatus.planned => AppColors.textTertiary,
    EpisodeStatus.inProgress => AppColors.warning,
    EpisodeStatus.complete => AppColors.accent,
  };
}

extension EpisodeDifficultyColor on EpisodeDifficulty {
  Color get color => switch (this) {
    EpisodeDifficulty.intermediate => AppColors.info,
    EpisodeDifficulty.advanced => AppColors.warning,
    EpisodeDifficulty.expert => AppColors.danger,
  };
}
