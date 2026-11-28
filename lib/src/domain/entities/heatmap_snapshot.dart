import 'heatmap_mode.dart';
import 'widget_rebuild_metric.dart';

/// Immutable snapshot of all tracked widget rebuild metrics.
final class HeatmapSnapshot {
  const HeatmapSnapshot({
    required this.mode,
    required this.totalRebuilds,
    required this.trackedCount,
    required this.hotWidgets,
    required this.metrics,
    required this.capturedAtIso,
    this.truncatedCount = 0,
  });

  final HeatmapMode mode;
  final int totalRebuilds;
  final int trackedCount;
  final int truncatedCount;
  final List<WidgetRebuildMetric> hotWidgets;
  final List<WidgetRebuildMetric> metrics;
  final String capturedAtIso;

  bool get isEmpty => totalRebuilds == 0 && metrics.isEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HeatmapSnapshot &&
        other.mode == mode &&
        other.totalRebuilds == totalRebuilds &&
        other.trackedCount == trackedCount &&
        other.truncatedCount == truncatedCount &&
        other.capturedAtIso == capturedAtIso &&
        _listEquals(other.hotWidgets, hotWidgets) &&
        _listEquals(other.metrics, metrics);
  }

  @override
  int get hashCode => Object.hash(
        mode,
        totalRebuilds,
        trackedCount,
        truncatedCount,
        capturedAtIso,
        Object.hashAll(hotWidgets),
        Object.hashAll(metrics),
      );

  static bool _listEquals(
    List<WidgetRebuildMetric> a,
    List<WidgetRebuildMetric> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
