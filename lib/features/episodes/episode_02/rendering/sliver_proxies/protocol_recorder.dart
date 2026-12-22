import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../../../../../shared/slivers/sliver_probe.dart';

/// Records the constraints and geometry observed by [RenderProtocolSliver].
///
/// Layout happens while widgets may not be marked dirty, so
/// [notifyListeners] is deferred to the end of the frame — the same timing
/// as [SliverProbeController]. The owner that creates a recorder must
/// [dispose] it.
class ProtocolRecorder extends ChangeNotifier
    implements ValueListenable<SliverSnapshot?> {
  SliverSnapshot? _value;
  bool _notificationScheduled = false;
  bool _disposed = false;

  /// The most recent snapshot, or null before the first layout.
  @override
  SliverSnapshot? get value => _value;

  /// Stores [snapshot] and notifies listeners after this frame.
  ///
  /// Called from [RenderProtocolSliver.performLayout]. A readout driven by
  /// this recorder therefore trails the sliver by one frame.
  void record(SliverSnapshot snapshot) {
    if (_disposed) {
      return;
    }
    final SliverSnapshot? previous = _value;
    if (previous != null && previous.sameLayoutAs(snapshot)) {
      return;
    }
    _value = snapshot;
    if (_notificationScheduled) {
      return;
    }
    _notificationScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notificationScheduled = false;
      if (!_disposed) {
        notifyListeners();
      }
    }, debugLabel: 'ProtocolRecorder.notify');
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
