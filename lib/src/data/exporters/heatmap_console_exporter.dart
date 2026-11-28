import '../../domain/constants/heatmap_limits.dart';
import '../../domain/entities/heatmap_labels.dart';
import '../../domain/entities/heatmap_snapshot.dart';
import '../../domain/usecases/export_heatmap_report_usecase.dart';
import 'heatmap_json_exporter.dart';

/// Produces sorted top-offender console tables using injected [HeatmapReportLabels].
final class HeatmapConsoleExporter implements HeatmapReportFormatter {
  const HeatmapConsoleExporter({
    this._jsonExporter = const HeatmapJsonExporter(),
  });

  final HeatmapJsonExporter _jsonExporter;

  @override
  String formatJson(HeatmapSnapshot snapshot) {
    return _jsonExporter.export(snapshot);
  }

  @override
  String formatConsole(
    HeatmapSnapshot snapshot, {
    required HeatmapReportLabels labels,
  }) {
    final buffer = StringBuffer()
      ..writeln('=== ${labels.reportTitle} ===')
      ..writeln(
        '${labels.modeLabel}: ${labels.modeNameBuilder(snapshot.mode)} | '
        '${labels.totalRebuildsLabel}: ${labels.countFormatter(snapshot.totalRebuilds)} | '
        '${labels.trackedWidgetsLabel}: ${labels.countFormatter(snapshot.trackedCount)} | '
        '${labels.hotWidgetsLabel}: ${labels.countFormatter(snapshot.hotWidgets.length)}',
      );

    if (snapshot.metrics.isEmpty) {
      buffer.writeln(labels.emptyLabel);
      return buffer.toString().trimRight();
    }

    final topMetrics =
        snapshot.metrics.take(HeatmapLimits.defaultTopOffenderCount);
    for (final metric in topMetrics) {
      final levelText = labels.heatLevelLabelBuilder(metric.heatLevel);
      final countText = labels.countFormatter(metric.count);
      buffer.writeln(
        '[${levelText.toUpperCase()}] ${metric.widgetName} '
        '(${metric.widgetKey}): $countText',
      );
    }

    return buffer.toString().trimRight();
  }
}
