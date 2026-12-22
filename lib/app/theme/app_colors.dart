import 'package:flutter/painting.dart';

/// The SliversKit palette: deep charcoal surfaces with a teal accent.
///
/// Surfaces step up in lightness (`background` < `surface` < `surfaceRaised`)
/// so depth is expressed by tone instead of shadows.
abstract final class AppColors {
  static const Color background = Color(0xFF0E1113);
  static const Color surface = Color(0xFF151A1D);
  static const Color surfaceRaised = Color(0xFF1C2226);
  static const Color outline = Color(0xFF2A3338);
  static const Color outlineStrong = Color(0xFF3B474D);

  static const Color accent = Color(0xFF2DD4BF);
  static const Color accentMuted = Color(0xFF134E48);
  static const Color onAccent = Color(0xFF04201C);

  static const Color textPrimary = Color(0xFFE6EDEF);
  static const Color textSecondary = Color(0xFF9AA8AE);
  static const Color textTertiary = Color(0xFF65737A);

  static const Color warning = Color(0xFFF2B866);
  static const Color danger = Color(0xFFF2777A);
  static const Color info = Color(0xFF7CB7F5);
}
