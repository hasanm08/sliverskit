import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// An uppercase eyebrow heading that introduces a section of a page.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Widget label = Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.textTertiary,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final Widget? trailing = this.trailing;
    if (trailing == null) {
      return label;
    }
    return Row(
      children: <Widget>[
        Expanded(child: label),
        trailing,
      ],
    );
  }
}
