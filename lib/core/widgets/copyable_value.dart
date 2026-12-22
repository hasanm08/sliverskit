import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';

/// A monospace value (a path or URL) with a button that copies it.
///
/// The app deliberately has no URL-launching dependency, so references are
/// presented as copyable text.
class CopyableValue extends StatelessWidget {
  const CopyableValue({super.key, required this.label, required this.value});

  /// What the value is, for example `Source`.
  final String label;
  final String value;

  Future<void> _copy(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copied $value')));
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: text.bodySmall?.copyWith(color: AppColors.textTertiary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTheme.mono(text.bodySmall)
                .copyWith(color: AppColors.textPrimary),
          ),
        ),
        IconButton(
          tooltip: 'Copy $label',
          iconSize: 16,
          visualDensity: VisualDensity.compact,
          color: AppColors.textSecondary,
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy_rounded),
        ),
      ],
    );
  }
}
