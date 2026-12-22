import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/layout.dart';
import '../../../shared/slivers/sliver_probe.dart';
import 'domain/models/lab_models.dart';
import 'presentation/sections/constraints_inspector.dart';
import 'presentation/sections/experiments_section.dart';
import 'presentation/sections/geometry_inspector.dart';
import 'presentation/sections/introduction_section.dart';
import 'presentation/widgets/lab_viewport.dart';
import 'rendering/sliver_proxies/protocol_recorder.dart';

/// Episode 2: an interactive laboratory for the sliver layout protocol.
///
/// The page places two scrollables side by side (or stacked): the
/// CustomScrollView under study, and the inspector. They are never nested
/// on the same axis.
class Episode02Page extends StatefulWidget {
  const Episode02Page({super.key});

  @override
  State<Episode02Page> createState() => _Episode02PageState();
}

class _Episode02PageState extends State<Episode02Page> {
  final ScrollController _scrollController = ScrollController();
  final ProtocolRecorder _recorder = ProtocolRecorder();
  final Map<LabTarget, SliverProbeController> _probes =
      <LabTarget, SliverProbeController>{
        for (final LabTarget target in LabTarget.values)
          if (target != LabTarget.protocol) target: SliverProbeController(),
      };
  final ValueNotifier<ScrollMetrics?> _scrollMetrics =
      ValueNotifier<ScrollMetrics?>(null);

  LabConfig _config = const LabConfig();

  @override
  void dispose() {
    _scrollController.dispose();
    _recorder.dispose();
    for (final SliverProbeController probe in _probes.values) {
      probe.dispose();
    }
    _scrollMetrics.dispose();
    super.dispose();
  }

  void _onConfigChanged(LabConfig config) {
    final bool experimentChanged = config.experiment != _config.experiment;
    setState(() => _config = config);
    if (experimentChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      });
    }
  }

  void _publishMetrics(ScrollMetrics metrics) {
    final ScrollMetrics copy = metrics.copyWith();
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollMetrics.value = copy;
        }
      });
    } else {
      _scrollMetrics.value = copy;
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth == 0) {
      _publishMetrics(notification.metrics);
    }
    return false;
  }

  void _resetScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _collapseHeader() {
    if (!_scrollController.hasClients) {
      return;
    }
    final double target = LabConfig.headerExpandedHeight.clamp(
      0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpTo(double pixels) {
    if (!_scrollController.hasClients) {
      return;
    }
    _scrollController.jumpTo(
      pixels.clamp(0, _scrollController.position.maxScrollExtent),
    );
  }

  ValueListenable<SliverSnapshot?> get _activeSnapshot {
    if (_config.selected == LabTarget.protocol ||
        _config.experiment != LabExperiment.laboratory) {
      return _recorder;
    }
    return _probes[_config.selected]!;
  }

  @override
  Widget build(BuildContext context) {
    final Widget viewport = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.outlineStrong),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: LabViewport(
            config: _config,
            scrollController: _scrollController,
            probes: _probes,
            recorder: _recorder,
          ),
        ),
      ),
    );

    final Widget panel = _LabPanel(
      config: _config,
      snapshot: _activeSnapshot,
      scrollMetrics: _scrollMetrics,
      onConfigChanged: _onConfigChanged,
      onReset: _resetScroll,
      onCollapseHeader: _collapseHeader,
      onExpandHeader: _resetScroll,
      onScrollPixels: _jumpTo,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Episode 02 · Constraints & Geometry'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reset scroll position',
            onPressed: _resetScroll,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const IntroductionSection(),
            const Divider(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool wide =
                      constraints.maxWidth >= Layout.wideBreakpoint;
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                            child: viewport,
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        SizedBox(width: 400, child: panel),
                      ],
                    );
                  }
                  return Column(
                    children: <Widget>[
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: viewport,
                        ),
                      ),
                      const Divider(),
                      Expanded(flex: 6, child: panel),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabPanel extends StatelessWidget {
  const _LabPanel({
    required this.config,
    required this.snapshot,
    required this.scrollMetrics,
    required this.onConfigChanged,
    required this.onReset,
    required this.onCollapseHeader,
    required this.onExpandHeader,
    required this.onScrollPixels,
  });

  final LabConfig config;
  final ValueListenable<SliverSnapshot?> snapshot;
  final ValueListenable<ScrollMetrics?> scrollMetrics;
  final ValueChanged<LabConfig> onConfigChanged;
  final VoidCallback onReset;
  final VoidCallback onCollapseHeader;
  final VoidCallback onExpandHeader;
  final ValueChanged<double> onScrollPixels;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final LabTarget target in config.availableTargets)
              ChoiceChip(
                label: Text(target.label),
                selected: target == config.selected,
                showCheckmark: false,
                onSelected: (_) =>
                    onConfigChanged(config.copyWith(selected: target)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilterChip(
              label: const Text('Pinned header'),
              selected: config.headerPinned,
              onSelected: config.experiment == LabExperiment.laboratory
                  ? (value) =>
                        onConfigChanged(config.copyWith(headerPinned: value))
                  : null,
            ),
            OutlinedButton(
              onPressed: onExpandHeader,
              child: const Text('Expand header'),
            ),
            OutlinedButton(
              onPressed: onCollapseHeader,
              child: const Text('Collapse header'),
            ),
            OutlinedButton(onPressed: onReset, child: const Text('Reset')),
          ],
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<SliverSnapshot?>(
          valueListenable: snapshot,
          builder: (context, snapshot, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ValueListenableBuilder<ScrollMetrics?>(
                  valueListenable: scrollMetrics,
                  builder: (context, metrics, _) {
                    final double maxScroll =
                        metrics != null && metrics.hasContentDimensions
                        ? metrics.maxScrollExtent
                        : 0;
                    return ExperimentsSection(
                      config: config,
                      snapshot: snapshot,
                      maxScrollOffset: maxScroll,
                      onConfigChanged: onConfigChanged,
                      onScrollPixels: onScrollPixels,
                    );
                  },
                ),
                const SizedBox(height: 16),
                ConstraintsInspector(snapshot: snapshot),
                const SizedBox(height: 16),
                GeometryInspector(snapshot: snapshot),
              ],
            );
          },
        ),
      ],
    );
  }
}
