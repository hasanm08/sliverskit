import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/utilities/format.dart';
import '../../domain/explanations/protocol_explanations.dart';

/// One live protocol field: value, teaching copy, and a flash when it
/// changes during scrolling.
class PropertyInspector extends StatefulWidget {
  const PropertyInspector({
    super.key,
    required this.explanation,
    required this.value,
  });

  final ProtocolExplanation explanation;
  final String value;

  /// Formats a logical-pixel field.
  factory PropertyInspector.extent({
    Key? key,
    required ProtocolExplanation explanation,
    required double value,
  }) {
    return PropertyInspector(
      key: key,
      explanation: explanation,
      value: formatExtent(value),
    );
  }

  @override
  State<PropertyInspector> createState() => _PropertyInspectorState();
}

class _PropertyInspectorState extends State<PropertyInspector> {
  bool _changed = false;
  Timer? _clearFlash;

  @override
  void didUpdateWidget(PropertyInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _changed = true;
      _clearFlash?.cancel();
      _clearFlash = Timer(const Duration(milliseconds: 700), () {
        if (mounted) {
          setState(() => _changed = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _clearFlash?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ProtocolExplanation explanation = widget.explanation;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _changed
            ? AppColors.accent.withValues(alpha: 0.10)
            : AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(
          color: _changed ? AppColors.accentMuted : AppColors.outline,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    explanation.name,
                    style: AppTheme.mono(text.bodySmall)
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
                Text(
                  widget.value,
                  style: AppTheme.mono(text.bodyMedium).copyWith(
                    color: _changed ? AppColors.accent : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(explanation.what, style: text.bodySmall),
            const SizedBox(height: 4),
            Text(
              'Why: ${explanation.why}',
              style: text.bodySmall?.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 2),
            Text(
              'If it changes: ${explanation.ifChanged}',
              style: text.bodySmall?.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 2),
            Text(
              'Scrolling: ${explanation.scrolling}',
              style: text.bodySmall?.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
