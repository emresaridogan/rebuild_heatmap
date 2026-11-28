/// Technical limits, defaults, and JSON schema keys for [rebuild_heatmap].
final class HeatmapLimits {
  const HeatmapLimits._();

  static const int maxTrackedWidgets = 200;
  static const int overlayThrottleMs = 120;
  static const int defaultWarmThreshold = 3;
  static const int defaultHotThreshold = 8;
  static const int defaultCriticalThreshold = 15;
  static const int defaultWindowMs = 5000;
  static const int defaultTopOffenderCount = 15;

  // Structured JSON schema keys (technical identifiers, not UI copy).
  static const String keyMode = 'mode';
  static const String keyTotalRebuilds = 'totalRebuilds';
  static const String keyTrackedCount = 'trackedCount';
  static const String keyTruncatedCount = 'truncatedCount';
  static const String keyHotWidgets = 'hotWidgets';
  static const String keyMetrics = 'metrics';
  static const String keyCapturedAtIso = 'capturedAtIso';
  static const String keyWidgetKey = 'widgetKey';
  static const String keyWidgetName = 'widgetName';
  static const String keyCount = 'count';
  static const String keyLastRebuildMs = 'lastRebuildMs';
  static const String keyHeatLevel = 'heatLevel';
  static const String keySource = 'source';
}
