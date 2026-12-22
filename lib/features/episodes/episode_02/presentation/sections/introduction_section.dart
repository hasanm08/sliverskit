import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/widgets/section_label.dart';
import '../widgets/protocol_flow.dart';

/// Episode title, protocol summary and the animated constraint/geometry
/// conversation.
class IntroductionSection extends StatelessWidget {
  const IntroductionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool compact = MediaQuery.sizeOf(context).height < 640;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, compact ? 4 : 8, 16, compact ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel('Episode 02'),
          const SizedBox(height: 6),
          Text('Sliver Constraints & Geometry', style: text.titleMedium),
          const SizedBox(height: 6),
          Text(
            compact
                ? 'Constraints go in. Geometry comes out. Slivers are laid '
                      'out on a main axis and a cross axis, not with '
                      'BoxConstraints.'
                : 'Box layout sends BoxConstraints down and a Size up. Sliver '
                      'layout is a different protocol: the viewport sends '
                      'SliverConstraints that describe where this sliver sits on the '
                      'main axis, and the sliver returns SliverGeometry that describes '
                      'how it scrolls, paints and displaces the next sliver. '
                      'Constraints go in. Geometry comes out.',
            style: text.bodySmall,
          ),
          if (!compact) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'Widget layer  →  RenderObject layer  →  viewport protocol',
              style: AppTheme.mono(text.labelSmall)
                  .copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 10),
            const ProtocolFlow(),
          ],
        ],
      ),
    );
  }
}
