import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_info.dart';
import '../../../core/widgets/tag.dart';

/// Project introduction at the top of the dashboard.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Tag(
          '${AppInfo.channelName} · ${AppInfo.series}',
          color: AppColors.accent,
        ),
        const SizedBox(height: 16),
        // The display size only fits the tagline on wide layouts.
        Text(
          AppInfo.tagline,
          style: MediaQuery.sizeOf(context).width < 600
              ? text.headlineSmall?.copyWith(fontSize: 28, height: 1.2)
              : text.displaySmall,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(
            'An engineering laboratory for Flutter\'s scrolling architecture. '
            'Ten episodes take you from composing built-in slivers to '
            'writing your own RenderSliver, with every demo backed by '
            'tested, documented source.',
            style: text.bodyLarge,
          ),
        ),
      ],
    );
  }
}
