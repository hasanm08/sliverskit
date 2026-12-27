import 'package:material_ui/material_ui.dart';

import '../../theme/discovery_colors.dart';

/// Shown when a filter or search returns nothing.
class DiscoveryEmptyState extends StatelessWidget {
  const DiscoveryEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        children: <Widget>[
          Icon(icon, color: DiscoveryColors.textSecondary, size: 32),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: text.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: text.bodyMedium),
        ],
      ),
    );
  }
}
