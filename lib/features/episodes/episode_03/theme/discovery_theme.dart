import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'discovery_colors.dart';

/// Applies the Lumen palette on top of the series theme.
///
/// The page installs this once. Sections then read `Theme.of(context)`
/// instead of repeating colors, and bottom sheets inherit it because
/// `showModalBottomSheet` captures the themes of its calling context.
abstract final class DiscoveryTheme {
  static ThemeData from(ThemeData base) {
    final TextTheme text = base.textTheme;
    TextStyle? primary(TextStyle? style, double spacing) => style?.copyWith(
      color: DiscoveryColors.textPrimary,
      fontWeight: FontWeight.w600,
      letterSpacing: spacing,
    );
    TextStyle? secondary(TextStyle? style) => style?.copyWith(
      color: DiscoveryColors.textSecondary,
      letterSpacing: 0,
      height: 1.4,
    );

    return base.copyWith(
      scaffoldBackgroundColor: DiscoveryColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: DiscoveryColors.accent,
        onPrimary: DiscoveryColors.onAccent,
        secondary: DiscoveryColors.secondary,
        surface: DiscoveryColors.surface,
        onSurface: DiscoveryColors.textPrimary,
        onSurfaceVariant: DiscoveryColors.textSecondary,
        outlineVariant: DiscoveryColors.divider,
      ),
      textTheme: text.copyWith(
        headlineMedium: primary(text.headlineMedium, -0.8),
        headlineSmall: primary(text.headlineSmall, -0.6),
        titleLarge: primary(text.titleLarge, -0.4),
        titleMedium: primary(text.titleMedium, -0.2),
        titleSmall: primary(text.titleSmall, -0.1),
        bodyMedium: secondary(text.bodyMedium),
        bodySmall: secondary(text.bodySmall),
        labelMedium: secondary(text.labelMedium),
        labelSmall: secondary(text.labelSmall),
      ),
    );
  }
}

/// Spacing shared by the app bar, the tabs and every section.
abstract final class DiscoveryLayout {
  static const double _gutter = 20;
  static const double _maxContentWidth = 840;

  /// Vertical space above each dashboard section.
  static const double sectionGap = 32;

  /// Horizontal inset that keeps content clear of display cutouts and
  /// centers it on wide screens.
  ///
  /// This is padding rather than a centered box, so horizontal strips can
  /// still bleed to the screen edge while they scroll.
  static double gutterOf(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    return math.max(
      _gutter + math.max(safe.left, safe.right),
      (width - _maxContentWidth) / 2,
    );
  }

  /// Space below the last section, clear of the home indicator.
  static double bottomInsetOf(BuildContext context) =>
      sectionGap + MediaQuery.paddingOf(context).bottom;
}
