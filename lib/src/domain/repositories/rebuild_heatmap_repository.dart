import '../entities/heatmap_mode.dart';
import '../entities/heatmap_snapshot.dart';
import '../entities/widget_rebuild_metric.dart';

/// Contract for recording widget rebuild metrics and observing snapshots.
abstract interface class RebuildHeatmapRepository {
  HeatmapMode get currentMode;

  void setMode(HeatmapMode mode);

  void recordRebuild({
    required String widgetKey,
    required String widgetName,
    RebuildSource source = RebuildSource.explicitTracker,
  });

  HeatmapSnapshot getSnapshot();

  Stream<HeatmapSnapshot> watchSnapshot();

  void reset();
}
