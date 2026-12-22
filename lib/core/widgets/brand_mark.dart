import 'package:flutter/widgets.dart';

import '../../app/theme/app_colors.dart';

/// The SliversKit mark: three stacked slabs, read as slivers in a viewport.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    final double slab = size * 0.24;
    final double gap = (size - slab * 3) / 2;
    Widget bar(double widthFactor, double alpha) {
      return Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: size * widthFactor,
          height: slab,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: alpha),
              borderRadius: BorderRadius.all(Radius.circular(slab / 3)),
            ),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Column(
          children: <Widget>[
            bar(1, 1),
            SizedBox(height: gap),
            bar(1, 0.6),
            SizedBox(height: gap),
            bar(0.62, 0.3),
          ],
        ),
      ),
    );
  }
}
