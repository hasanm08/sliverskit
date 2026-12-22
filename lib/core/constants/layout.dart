/// Spacing scale and layout limits shared by every screen.
abstract final class Layout {
  static const double gap4 = 4;
  static const double gap8 = 8;
  static const double gap12 = 12;
  static const double gap16 = 16;
  static const double gap24 = 24;
  static const double gap32 = 32;
  static const double gap48 = 48;

  /// Minimum horizontal page margin.
  static const double pageMargin = 20;

  /// Reading content is centered and never grows wider than this.
  static const double maxContentWidth = 920;

  /// Above this width, tool screens place their panels side by side.
  static const double wideBreakpoint = 840;

  /// Horizontal padding that centers content of at most [maxContentWidth]
  /// inside [availableWidth], never dropping below [pageMargin].
  static double horizontalInset(double availableWidth) {
    final double centered = (availableWidth - maxContentWidth) / 2;
    return centered > pageMargin ? centered : pageMargin;
  }
}
