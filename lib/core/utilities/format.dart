/// Formats a logical-pixel [value] for technical readouts.
///
/// Slivers legitimately report infinite extents (for example
/// `maxPaintExtent` of an unbounded sliver), so infinities are rendered as a
/// symbol instead of the default `Infinity`.
String formatExtent(double value, {int fractionDigits = 1}) {
  if (value.isNaN) {
    return 'NaN';
  }
  if (value.isInfinite) {
    return value.isNegative ? '-∞' : '∞';
  }
  // Avoid printing "-0.0" for tiny negative rounding residue.
  final String text = value.toStringAsFixed(fractionDigits);
  return double.parse(text) == 0 ? 0.toStringAsFixed(fractionDigits) : text;
}

/// Pads an episode [number] to two digits, as used in titles and paths.
String formatEpisodeNumber(int number) => number.toString().padLeft(2, '0');
