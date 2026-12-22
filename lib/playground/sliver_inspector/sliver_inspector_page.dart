import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/constants/layout.dart';
import '../../shared/slivers/sliver_probe.dart';
import 'demo_viewport.dart';
import 'inspector_config.dart';
import 'inspector_panel.dart';

/// Interactive playground: a configurable scroll view beside a live readout
/// of the constraints and geometry of any of its slivers.
class SliverInspectorPage extends StatefulWidget {
  const SliverInspectorPage({super.key});

  @override
  State<SliverInspectorPage> createState() => _SliverInspectorPageState();
}

class _SliverInspectorPageState extends State<SliverInspectorPage> {
  // Owned by this State: created here, disposed in dispose().
  final ScrollController _scrollController = ScrollController();
  final Map<ProbeTarget, SliverProbeController> _probes =
      <ProbeTarget, SliverProbeController>{
        for (final ProbeTarget target in ProbeTarget.values)
          target: SliverProbeController(),
      };
  final ValueNotifier<ScrollMetrics?> _scrollMetrics =
      ValueNotifier<ScrollMetrics?>(null);

  InspectorConfig _config = const InspectorConfig();
  ProbeTarget _selected = ProbeTarget.header;

  @override
  void dispose() {
    _scrollController.dispose();
    for (final SliverProbeController probe in _probes.values) {
      probe.dispose();
    }
    _scrollMetrics.dispose();
    super.dispose();
  }

  void _onConfigChanged(InspectorConfig config) {
    setState(() {
      _config = config;
      if (!config.availableTargets.contains(_selected)) {
        _selected = ProbeTarget.list;
      }
    });
  }

  void _publishMetrics(ScrollMetrics metrics) {
    // Keep a detached copy: during scroll updates `metrics` is the live
    // ScrollPosition, which would compare identical to the previous value.
    final ScrollMetrics copy = metrics.copyWith();
    // Scroll notifications can be dispatched while the viewport is laying
    // out, when listeners must not rebuild. Defer those to the frame's end.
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

  bool _onMetricsNotification(ScrollMetricsNotification notification) {
    if (notification.depth == 0) {
      _publishMetrics(notification.metrics);
    }
    return false;
  }

  void _scrollTo(double Function(ScrollPosition position) target) {
    if (!_scrollController.hasClients) {
      return;
    }
    _scrollController.animateTo(
      target(_scrollController.position),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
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
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetricsNotification,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScrollNotification,
            child: DemoViewport(
              config: _config,
              scrollController: _scrollController,
              probes: _probes,
              selected: _selected,
            ),
          ),
        ),
      ),
    );

    final Widget panel = InspectorPanel(
      config: _config,
      selected: _selected,
      probe: _probes[_selected]!,
      scrollMetrics: _scrollMetrics,
      onSelect: (target) => setState(() => _selected = target),
      onConfigChanged: _onConfigChanged,
      onScrollToStart: () => _scrollTo((position) => position.minScrollExtent),
      onScrollToEnd: () => _scrollTo((position) => position.maxScrollExtent),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sliver Inspector')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool wide = constraints.maxWidth >= Layout.wideBreakpoint;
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
                  SizedBox(width: 380, child: panel),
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
    );
  }
}
