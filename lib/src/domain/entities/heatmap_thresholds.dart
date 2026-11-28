import '../constants/heatmap_limits.dart';

/// Immutable threshold configuration for [HeatLevel] classification.
final class HeatmapThresholds {
  const HeatmapThresholds({
    this.warmCount = HeatmapLimits.defaultWarmThreshold,
    this.hotCount = HeatmapLimits.defaultHotThreshold,
    this.criticalCount = HeatmapLimits.defaultCriticalThreshold,
    this.windowMs = HeatmapLimits.defaultWindowMs,
  });

  final int warmCount;
  final int hotCount;
  final int criticalCount;
  final int windowMs;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HeatmapThresholds &&
        other.warmCount == warmCount &&
        other.hotCount == hotCount &&
        other.criticalCount == criticalCount &&
        other.windowMs == windowMs;
  }

  @override
  int get hashCode =>
      Object.hash(warmCount, hotCount, criticalCount, windowMs);
}
