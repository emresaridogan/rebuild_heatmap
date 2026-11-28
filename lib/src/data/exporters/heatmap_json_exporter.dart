import 'dart:convert';

import '../../domain/constants/heatmap_limits.dart';
import '../../domain/entities/heatmap_snapshot.dart';
import '../../domain/entities/widget_rebuild_metric.dart';

/// Produces structured JSON strings from [HeatmapSnapshot] without PII.
final class HeatmapJsonExporter {
  const HeatmapJsonExporter();

  Map<String, Object?> toJsonMap(HeatmapSnapshot snapshot) {
    return <String, Object?>{
      HeatmapLimits.keyMode: snapshot.mode.name,
      HeatmapLimits.keyTotalRebuilds: snapshot.totalRebuilds,
      HeatmapLimits.keyTrackedCount: snapshot.trackedCount,
      HeatmapLimits.keyTruncatedCount: snapshot.truncatedCount,
      HeatmapLimits.keyCapturedAtIso: snapshot.capturedAtIso,
      HeatmapLimits.keyHotWidgets:
          snapshot.hotWidgets.map(_metricToMap).toList(growable: false),
      HeatmapLimits.keyMetrics:
          snapshot.metrics.map(_metricToMap).toList(growable: false),
    };
  }

  String export(HeatmapSnapshot snapshot, {bool pretty = true}) {
    final map = toJsonMap(snapshot);
    if (!pretty) {
      return jsonEncode(map);
    }
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(map);
  }

  Map<String, Object?> _metricToMap(WidgetRebuildMetric metric) {
    return <String, Object?>{
      HeatmapLimits.keyWidgetKey: metric.widgetKey,
      HeatmapLimits.keyWidgetName: metric.widgetName,
      HeatmapLimits.keyCount: metric.count,
      HeatmapLimits.keyLastRebuildMs:
          (metric.lastRebuildMs * 100).roundToDouble() / 100.0,
      HeatmapLimits.keyHeatLevel: metric.heatLevel.name,
      HeatmapLimits.keySource: metric.source.name,
    };
  }
}
