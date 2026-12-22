import 'package:flutter_test/flutter_test.dart';
import 'package:sliverskit/core/constants/layout.dart';
import 'package:sliverskit/core/utilities/format.dart';

void main() {
  group('formatExtent', () {
    test('rounds to one fraction digit by default', () {
      expect(formatExtent(12.345), '12.3');
      expect(formatExtent(0), '0.0');
    });

    test('honors fractionDigits', () {
      expect(formatExtent(12.6, fractionDigits: 0), '13');
    });

    test('renders infinities and NaN as symbols', () {
      expect(formatExtent(double.infinity), '∞');
      expect(formatExtent(double.negativeInfinity), '-∞');
      expect(formatExtent(double.nan), 'NaN');
    });

    test('never prints negative zero', () {
      expect(formatExtent(-0.0), '0.0');
      expect(formatExtent(-0.01), '0.0');
      expect(formatExtent(-0.4, fractionDigits: 0), '0');
    });
  });

  test('formatEpisodeNumber pads to two digits', () {
    expect(formatEpisodeNumber(3), '03');
    expect(formatEpisodeNumber(10), '10');
  });

  group('Layout.horizontalInset', () {
    test('uses the page margin on narrow widths', () {
      expect(Layout.horizontalInset(360), Layout.pageMargin);
      expect(Layout.horizontalInset(Layout.maxContentWidth), Layout.pageMargin);
    });

    test('centers content on wide widths', () {
      const double width = Layout.maxContentWidth + 400;
      expect(Layout.horizontalInset(width), 200);
      expect(width - 2 * Layout.horizontalInset(width), Layout.maxContentWidth);
    });
  });
}
