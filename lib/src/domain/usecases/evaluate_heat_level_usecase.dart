import '../entities/heat_level.dart';
import '../entities/heatmap_thresholds.dart';

/// Pure Dart evaluator that maps rebuild counts to [HeatLevel].
final class EvaluateHeatLevelUseCase {
  const EvaluateHeatLevelUseCase({
    this.thresholds = const HeatmapThresholds(),
  });

  final HeatmapThresholds thresholds;

  HeatLevel call(int count) {
    if (count >= thresholds.criticalCount) {
      return HeatLevel.critical;
    }
    if (count >= thresholds.hotCount) {
      return HeatLevel.hot;
    }
    if (count >= thresholds.warmCount) {
      return HeatLevel.warm;
    }
    return HeatLevel.cool;
  }
}
