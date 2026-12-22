import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// A small, non-interactive label pill.
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.color = AppColors.textSecondary});

  final String label;

  /// Tint for the text and border; the fill is a faint wash of it.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: const BorderRadius.all(Radius.circular(6)),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            letterSpacing: 0.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
