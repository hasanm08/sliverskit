import 'package:material_ui/material_ui.dart';

import 'demo_support.dart';

/// The built-in grid delegates compared by [SliverGridDemo].
enum GridMode {
  fixedCount(
    'Fixed count',
    'SliverGridDelegateWithFixedCrossAxisCount: the number of columns is '
        'fixed and tiles grow with the viewport.',
  ),
  maxExtent(
    'Max extent',
    'SliverGridDelegateWithMaxCrossAxisExtent: tiles have a maximum width '
        'and the number of columns follows the viewport.',
  );

  const GridMode(this.label, this.explanation);

  final String label;
  final String explanation;
}

/// A lazy SliverGrid whose delegate is configurable at runtime.
class SliverGridDemo extends StatefulWidget {
  const SliverGridDemo({super.key});

  static const int tileCount = 600;
  static const double spacing = 8;

  @override
  State<SliverGridDemo> createState() => _SliverGridDemoState();
}

class _SliverGridDemoState extends State<SliverGridDemo> {
  static const Map<String, double> _aspectRatios = <String, double>{
    '1:1': 1,
    '3:2': 1.5,
    '2:3': 2 / 3,
  };

  // Owned by this State: created here, disposed in dispose().
  final BuildCounter _built = BuildCounter();

  GridMode _mode = GridMode.fixedCount;
  int _columns = 3;
  double _maxTileExtent = 140;
  double _aspectRatio = 1;

  @override
  void dispose() {
    _built.dispose();
    super.dispose();
  }

  SliverGridDelegate get _delegate => switch (_mode) {
    GridMode.fixedCount => SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _columns,
      mainAxisSpacing: SliverGridDemo.spacing,
      crossAxisSpacing: SliverGridDemo.spacing,
      childAspectRatio: _aspectRatio,
    ),
    GridMode.maxExtent => SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: _maxTileExtent,
      mainAxisSpacing: SliverGridDemo.spacing,
      crossAxisSpacing: SliverGridDemo.spacing,
      childAspectRatio: _aspectRatio,
    ),
  };

  Widget _slider() {
    switch (_mode) {
      case GridMode.fixedCount:
        return _LabeledSlider(
          label: 'Columns: $_columns',
          child: Slider(
            value: _columns.toDouble(),
            min: 2,
            max: 6,
            divisions: 4,
            onChanged: (value) => setState(() => _columns = value.round()),
          ),
        );
      case GridMode.maxExtent:
        return _LabeledSlider(
          label: 'Max width: ${_maxTileExtent.round()}',
          child: Slider(
            value: _maxTileExtent,
            min: 80,
            max: 240,
            divisions: 16,
            onChanged: (value) => setState(() => _maxTileExtent = value),
          ),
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
                for (final GridMode mode in GridMode.values)
                  ChoiceChip(
                    label: Text(mode.label),
                    selected: _mode == mode,
                    onSelected: (_) => setState(() => _mode = mode),
                  ),
              ],
            ),
            _slider(),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text('Aspect', style: text.bodySmall),
                for (final MapEntry<String, double> ratio
                    in _aspectRatios.entries)
                  ChoiceChip(
                    label: Text(ratio.key),
                    selected: _aspectRatio == ratio.value,
                    onSelected: (_) =>
                        setState(() => _aspectRatio = ratio.value),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(_mode.explanation, style: text.bodySmall),
            const SizedBox(height: 6),
            BuiltCountLabel(
              counter: _built,
              total: SliverGridDemo.tileCount,
              noun: 'tiles',
            ),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid.builder(
                  gridDelegate: _delegate,
                  itemCount: SliverGridDemo.tileCount,
                  itemBuilder: (context, index) => BuildCounted(
                    counter: _built,
                    child: DemoTile(index: index),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 104,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(child: child),
      ],
    );
  }
}
