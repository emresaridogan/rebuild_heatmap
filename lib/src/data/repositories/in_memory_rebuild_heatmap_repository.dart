import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import '../../domain/constants/heatmap_limits.dart';
import '../../domain/entities/heat_level.dart';
import '../../domain/entities/heatmap_mode.dart';
import '../../domain/entities/heatmap_snapshot.dart';
import '../../domain/entities/widget_rebuild_metric.dart';
import '../../domain/repositories/rebuild_heatmap_repository.dart';
import '../../domain/usecases/evaluate_heat_level_usecase.dart';

/// Bounded in-memory [RebuildHeatmapRepository] with <1ms silent counter updates.
final class InMemoryRebuildHeatmapRepository
    implements RebuildHeatmapRepository {
  InMemoryRebuildHeatmapRepository({
    HeatmapMode initialMode = HeatmapMode.inspector,
    this._evaluator = const EvaluateHeatLevelUseCase(),
    int maxTrackedWidgets = HeatmapLimits.maxTrackedWidgets,
    int notifyDebounceMs = HeatmapLimits.overlayThrottleMs,
  }) : _mode = initialMode,
       _maxTrackedWidgets = math.max(1, maxTrackedWidgets),
       _notifyDebounceDuration = Duration(
         milliseconds: math.max(16, notifyDebounceMs),
       ) {
    _clock.start();
  }

  final EvaluateHeatLevelUseCase _evaluator;
  final int _maxTrackedWidgets;
  final Duration _notifyDebounceDuration;
  final Stopwatch _clock = Stopwatch();
  final LinkedHashMap<String, _MutableMetric> _entries =
      LinkedHashMap<String, _MutableMetric>();
  final StreamController<HeatmapSnapshot> _controller =
      StreamController<HeatmapSnapshot>.broadcast();

  HeatmapMode _mode;
  int _totalRebuilds = 0;
  int _truncatedCount = 0;
  Timer? _notifyTimer;
  bool _isDisposed = false;

  @override
  HeatmapMode get currentMode => _mode;

  @override
  void setMode(HeatmapMode mode) {
    if (_isDisposed || _mode == mode) return;
    _mode = mode;
    _emitNow();
  }

  @override
  void recordRebuild({
    required String widgetKey,
    required String widgetName,
    RebuildSource source = RebuildSource.explicitTracker,
  }) {
    if (_isDisposed || widgetKey.isEmpty) return;
    _totalRebuilds++;
    final elapsedMs = _clock.elapsedMicroseconds / 1000.0;

    final existing = _entries.remove(widgetKey);
    if (existing != null) {
      existing.count++;
      existing.lastRebuildMs = elapsedMs;
      existing.source = source;
      _entries[widgetKey] = existing;
    } else {
      if (_entries.length >= _maxTrackedWidgets) {
        _entries.remove(_entries.keys.first);
        _truncatedCount++;
      }
      _entries[widgetKey] = _MutableMetric(
        widgetKey: widgetKey,
        widgetName: widgetName.isEmpty ? widgetKey : widgetName,
        count: 1,
        lastRebuildMs: elapsedMs,
        source: source,
      );
    }

    // In silentProduction mode without active listeners, skip snapshot allocation.
    if (_controller.hasListener) {
      _scheduleEmit();
    }
  }

  @override
  HeatmapSnapshot getSnapshot() {
    final sorted = _entries.values
        .map(
          (entry) => WidgetRebuildMetric(
            widgetKey: entry.widgetKey,
            widgetName: entry.widgetName,
            count: entry.count,
            lastRebuildMs: entry.lastRebuildMs,
            heatLevel: _evaluator(entry.count),
            source: entry.source,
          ),
        )
        .toList(growable: false)
      ..sort((a, b) => b.count.compareTo(a.count));

    final hot = sorted
        .where(
          (item) =>
              item.heatLevel == HeatLevel.hot ||
              item.heatLevel == HeatLevel.critical,
        )
        .toList(growable: false);

    return HeatmapSnapshot(
      mode: _mode,
      totalRebuilds: _totalRebuilds,
      trackedCount: sorted.length,
      truncatedCount: _truncatedCount,
      hotWidgets: List<WidgetRebuildMetric>.unmodifiable(hot),
      metrics: List<WidgetRebuildMetric>.unmodifiable(sorted),
      capturedAtIso: DateTime.now().toUtc().toIso8601String(),
    );
  }

  @override
  Stream<HeatmapSnapshot> watchSnapshot() => _controller.stream;

  @override
  void reset() {
    if (_isDisposed) return;
    _notifyTimer?.cancel();
    _notifyTimer = null;
    _entries.clear();
    _totalRebuilds = 0;
    _truncatedCount = 0;
    _emitNow();
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _notifyTimer?.cancel();
    _notifyTimer = null;
    _clock.stop();
    _entries.clear();
    unawaited(_controller.close());
  }

  void _scheduleEmit() {
    if (_isDisposed || _notifyTimer?.isActive == true) return;
    _notifyTimer = Timer(_notifyDebounceDuration, _emitNow);
  }

  void _emitNow() {
    if (_isDisposed || _controller.isClosed || !_controller.hasListener) return;
    _controller.add(getSnapshot());
  }
}

final class _MutableMetric {
  _MutableMetric({
    required this.widgetKey,
    required this.widgetName,
    required this.count,
    required this.lastRebuildMs,
    required this.source,
  });

  final String widgetKey;
  final String widgetName;
  int count;
  double lastRebuildMs;
  RebuildSource source;
}
