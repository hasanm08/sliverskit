import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import 'demo_support.dart';

/// The list slivers compared by [SliverListDemo].
enum ListVariant {
  builder(
    'builder',
    'SliverList.builder',
    'Children are built on demand and measured one by one, so each row can '
        'have its own height.',
  ),
  separated(
    'separated',
    'SliverList.separated',
    'Like builder, with a separator built lazily between every two rows.',
  ),
  fixedExtent(
    'fixed extent',
    'SliverFixedExtentList',
    'Every row has the same extent, so the sliver computes which rows are '
        'visible without measuring any of them.',
  );

  const ListVariant(this.label, this.sliverType, this.explanation);

  final String label;
  final String sliverType;
  final String explanation;
}

/// Three ways to build a lazy list sliver over the same 10,000 items.
class SliverListDemo extends StatefulWidget {
  const SliverListDemo({super.key});

  static const int itemCount = 10000;
  static const double fixedItemExtent = 56;

  @override
  State<SliverListDemo> createState() => _SliverListDemoState();
}

class _SliverListDemoState extends State<SliverListDemo> {
  // Owned by this State: created here, disposed in dispose().
  final BuildCounter _built = BuildCounter();

  ListVariant _variant = ListVariant.builder;

  @override
  void dispose() {
    _built.dispose();
    super.dispose();
  }

  /// Row heights vary in the non-fixed variants to show that SliverList
  /// measures each child.
  static double _variableHeight(int index) => 48 + (index % 3) * 16;

  Widget _row(int index, {double? height, bool divider = true}) {
    return BuildCounted(
      counter: _built,
      child: DemoRow(index: index, height: height, divider: divider),
    );
  }

  Widget _buildSliver() {
    switch (_variant) {
      case ListVariant.builder:
        return SliverList.builder(
          itemCount: SliverListDemo.itemCount,
          itemBuilder: (context, index) =>
              _row(index, height: _variableHeight(index)),
        );
      case ListVariant.separated:
        return SliverList.separated(
          itemCount: SliverListDemo.itemCount,
          itemBuilder: (context, index) =>
              _row(index, height: _variableHeight(index), divider: false),
          separatorBuilder: (context, index) => const Divider(
            height: 9,
            thickness: 1,
            indent: 36,
            color: AppColors.accentMuted,
          ),
        );
      case ListVariant.fixedExtent:
        return SliverFixedExtentList.builder(
          itemExtent: SliverListDemo.fixedItemExtent,
          itemCount: SliverListDemo.itemCount,
          itemBuilder: (context, index) => _row(index),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        DemoControls(
          children: <Widget>[
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final ListVariant variant in ListVariant.values)
                  ChoiceChip(
                    label: Text(variant.label),
                    selected: _variant == variant,
                    onSelected: (_) => setState(() => _variant = variant),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${_variant.sliverType}: ${_variant.explanation}',
              style: text.bodySmall,
            ),
            const SizedBox(height: 6),
            BuiltCountLabel(
              counter: _built,
              total: SliverListDemo.itemCount,
              noun: 'items',
            ),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            // A new key per variant resets the scroll offset, which would
            // otherwise point at a different item after switching.
            key: ValueKey<ListVariant>(_variant),
            slivers: <Widget>[_buildSliver()],
          ),
        ),
      ],
    );
  }
}
