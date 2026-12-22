import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_theme.dart';
import '../../../../../shared/slivers/sliver_probe.dart';
import '../../domain/models/lab_models.dart';
import '../../rendering/render_sliver/protocol_sliver.dart';
import '../../rendering/sliver_proxies/protocol_recorder.dart';

/// The laboratory's CustomScrollView. Owns no controllers.
///
/// Every sliver is a real Flutter sliver. The protocol sliver is a custom
/// [RenderSliver]; the rest are framework slivers wrapped in [SliverProbe]
/// so the inspectors can read their actual constraints and geometry.
class LabViewport extends StatelessWidget {
  const LabViewport({
    super.key,
    required this.config,
    required this.scrollController,
    required this.probes,
    required this.recorder,
  });

  static const Key viewportKey = Key('lab-viewport');

  final LabConfig config;
  final ScrollController scrollController;
  final Map<LabTarget, SliverProbeController> probes;
  final ProtocolRecorder recorder;

  static const ProtocolSliverPaint paintStyle = ProtocolSliverPaint(
    fill: Color(0xFF16332F),
    border: AppColors.accentMuted,
    tick: Color(0xFF2A4A46),
    label: AppColors.textSecondary,
    accent: AppColors.accent,
  );

  Widget _probe(LabTarget target, Widget sliver) {
    return SliverProbe(
      key: ValueKey<LabTarget>(target),
      controller: probes[target]!,
      sliver: sliver,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: viewportKey,
      controller: scrollController,
      slivers: _slivers(context),
    );
  }

  List<Widget> _slivers(BuildContext context) {
    switch (config.experiment) {
      case LabExperiment.laboratory:
        return _laboratorySlivers();
      case LabExperiment.scrollOffset:
        return _scrollOffsetSlivers();
      case LabExperiment.paintExtent:
        return _paintExtentSlivers();
      case LabExperiment.layoutExtent:
        return _layoutExtentSlivers();
    }
  }

  List<Widget> _laboratorySlivers() {
    return <Widget>[
      _probe(
        LabTarget.header,
        SliverAppBar(
          automaticallyImplyLeading: false,
          primary: false,
          pinned: config.headerPinned,
          expandedHeight: LabConfig.headerExpandedHeight,
          backgroundColor: AppColors.surfaceRaised,
          surfaceTintColor: Colors.transparent,
          flexibleSpace: const FlexibleSpaceBar(
            title: Text('SliverAppBar'),
            titlePadding: EdgeInsets.all(16),
          ),
        ),
      ),
      _protocolSliver(),
      _probe(
        LabTarget.grid,
        SliverPadding(
          padding: const EdgeInsets.all(10),
          sliver: SliverGrid.count(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.5,
            children: <Widget>[for (int i = 0; i < 6; i++) _GridTile(index: i)],
          ),
        ),
      ),
      _probe(
        LabTarget.list,
        SliverList.builder(
          itemCount: config.listItemCount,
          itemBuilder: (context, index) => _ListRow(index: index),
        ),
      ),
    ];
  }

  List<Widget> _scrollOffsetSlivers() {
    return <Widget>[
      const SliverToBoxAdapter(
        child: _Caption('Scroll to change scrollOffset of the protocol sliver'),
      ),
      _protocolSliver(),
      _fillerList(),
    ];
  }

  List<Widget> _paintExtentSlivers() {
    return <Widget>[
      SliverToBoxAdapter(
        child: SizedBox(
          height: config.precedingExtent,
          child: const ColoredBox(
            color: AppColors.surfaceRaised,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Preceding sliver · consumes layoutExtent'),
              ),
            ),
          ),
        ),
      ),
      _protocolSliver(),
      _fillerList(),
    ];
  }

  List<Widget> _layoutExtentSlivers() {
    return <Widget>[
      _protocolSliver(
        label: config.protocolMode == ProtocolLayoutMode.pinned
            ? 'Pinned protocol sliver'
            : 'Flowing protocol sliver',
      ),
      const SliverToBoxAdapter(child: _NextSliverBanner()),
      _fillerList(),
    ];
  }

  Widget _protocolSliver({String label = 'ProtocolSliver'}) {
    // The protocol sliver records its own constraints and geometry. A probe
    // around it would see the same values; recording inside the custom
    // RenderSliver is what the episode asks the inspector to display.
    return ProtocolSliver(
      scrollExtent: config.effectiveProtocolExtent,
      mode: config.experiment == LabExperiment.layoutExtent
          ? config.protocolMode
          : ProtocolLayoutMode.flowing,
      paintStyle: paintStyle,
      recorder: recorder,
      label: label,
    );
  }

  Widget _fillerList() {
    return SliverList.builder(
      itemCount: config.listItemCount,
      itemBuilder: (context, index) => _ListRow(index: index),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textTertiary),
      ),
    );
  }
}

class _NextSliverBanner extends StatelessWidget {
  const _NextSliverBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Text(
        'Next sliver · position follows layoutExtent',
        style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
            .copyWith(color: AppColors.info),
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
      ),
      child: Center(
        child: Text(
          'G$index',
          style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
              .copyWith(color: AppColors.accent),
        ),
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Text(
        'Item $index',
        style: AppTheme.mono(Theme.of(context).textTheme.bodySmall)
            .copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
