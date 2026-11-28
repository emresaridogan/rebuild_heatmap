import 'heat_level.dart';
import 'heatmap_mode.dart';
import 'widget_rebuild_metric.dart';

/// Custom badge text builder delegated to the host app's l10n layer.
typedef HeatmapBadgeTextBuilder = String Function(WidgetRebuildMetric metric);

/// Externalized badge label contract (zero hardcoded text in package UI).
final class HeatmapLabels {
  const HeatmapLabels({
    required this.heatLevelLabelBuilder,
    required this.countFormatter,
    this.badgeTextBuilder,
  });

  final String Function(HeatLevel level) heatLevelLabelBuilder;
  final String Function(int count) countFormatter;
  final HeatmapBadgeTextBuilder? badgeTextBuilder;

  String resolveBadgeText(WidgetRebuildMetric metric) {
    final custom = badgeTextBuilder;
    if (custom != null) {
      return custom(metric);
    }
    final countText = countFormatter(metric.count);
    final levelText = heatLevelLabelBuilder(metric.heatLevel);
    return '$countText · $levelText';
  }
}

/// Externalized report label contract for console export (zero hardcoded text).
final class HeatmapReportLabels {
  const HeatmapReportLabels({
    required this.reportTitle,
    required this.modeLabel,
    required this.totalRebuildsLabel,
    required this.trackedWidgetsLabel,
    required this.hotWidgetsLabel,
    required this.emptyLabel,
    required this.modeNameBuilder,
    required this.heatLevelLabelBuilder,
    required this.countFormatter,
  });

  final String reportTitle;
  final String modeLabel;
  final String totalRebuildsLabel;
  final String trackedWidgetsLabel;
  final String hotWidgetsLabel;
  final String emptyLabel;
  final String Function(HeatmapMode mode) modeNameBuilder;
  final String Function(HeatLevel level) heatLevelLabelBuilder;
  final String Function(int count) countFormatter;
}
