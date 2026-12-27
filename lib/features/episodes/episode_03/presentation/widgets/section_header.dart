import 'package:material_ui/material_ui.dart';

/// Title row used above every dashboard section.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.detail});

  final String title;

  /// Optional supporting text aligned to the trailing edge.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: text.titleLarge),
            ),
          ),
          if (detail != null) Text(detail!, style: text.bodySmall),
        ],
      ),
    );
  }
}
