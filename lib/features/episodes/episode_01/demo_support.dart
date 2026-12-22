import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';

/// Counts how many children of a lazy sliver are currently built.
///
/// Children report through [BuildCounted]. Elements are mounted and
/// unmounted while the framework is building or finalizing the tree, when
/// listeners must not rebuild, so the notification is deferred to the end
/// of the frame.
///
/// The owner that creates a counter must [dispose] it.
class BuildCounter extends ChangeNotifier implements ValueListenable<int> {
  int _value = 0;
  bool _notificationScheduled = false;
  bool _disposed = false;

  /// The number of [BuildCounted] widgets currently in the tree.
  @override
  int get value => _value;

  void _add(int delta) {
    if (_disposed) {
      return;
    }
    _value += delta;
    if (_notificationScheduled) {
      return;
    }
    _notificationScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notificationScheduled = false;
      if (!_disposed) {
        notifyListeners();
      }
    }, debugLabel: 'BuildCounter.notify');
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Registers itself with [counter] for as long as it is in the tree.
class BuildCounted extends StatefulWidget {
  const BuildCounted({super.key, required this.counter, required this.child});

  final BuildCounter counter;
  final Widget child;

  @override
  State<BuildCounted> createState() => _BuildCountedState();
}

class _BuildCountedState extends State<BuildCounted> {
  @override
  void initState() {
    super.initState();
    widget.counter._add(1);
  }

  @override
  void didUpdateWidget(BuildCounted oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.counter, widget.counter)) {
      oldWidget.counter._add(-1);
      widget.counter._add(1);
    }
  }

  @override
  void dispose() {
    widget.counter._add(-1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Readout of how many of [total] children a lazy sliver has built.
class BuiltCountLabel extends StatelessWidget {
  const BuiltCountLabel({
    super.key,
    required this.counter,
    required this.total,
    required this.noun,
  });

  final BuildCounter counter;
  final int total;

  /// Plural name of the children, for example `items`.
  final String noun;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTheme.mono(Theme.of(context).textTheme.bodySmall)
        .copyWith(color: AppColors.accent);
    return ValueListenableBuilder<int>(
      valueListenable: counter,
      builder: (context, built, _) => Text(
        '$built of $total $noun built (visible + cache extent)',
        style: style,
      ),
    );
  }
}

/// The strip of controls above a demo's scroll view.
class DemoControls extends StatelessWidget {
  const DemoControls({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

const List<Color> _tileHues = <Color>[
  AppColors.accent,
  AppColors.info,
  AppColors.warning,
  AppColors.danger,
];

/// A numbered tile for grid demos, tinted by [index].
class DemoTile extends StatelessWidget {
  const DemoTile({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final Color hue = _tileHues[index % _tileHues.length];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: hue.withValues(alpha: 0.14),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(color: hue.withValues(alpha: 0.4)),
      ),
      child: Center(
        child: Text(
          'Tile $index',
          maxLines: 1,
          overflow: TextOverflow.clip,
          softWrap: false,
          style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
              .copyWith(color: hue),
        ),
      ),
    );
  }
}

/// A numbered row for list demos.
class DemoRow extends StatelessWidget {
  const DemoRow({
    super.key,
    required this.index,
    this.height,
    this.divider = true,
  });

  final int index;

  /// Fixed height, or null to fill the extent the sliver imposes.
  final double? height;

  final bool divider;

  @override
  Widget build(BuildContext context) {
    final Color hue = _tileHues[index % _tileHues.length];
    return Container(
      height: height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: divider
            ? const Border(bottom: BorderSide(color: AppColors.outline))
            : null,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: hue, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Item $index',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.mono(Theme.of(context).textTheme.bodyMedium)
                  .copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
