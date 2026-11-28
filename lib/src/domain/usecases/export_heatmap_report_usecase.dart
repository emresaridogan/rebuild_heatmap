import '../entities/heatmap_labels.dart';
import '../entities/heatmap_snapshot.dart';
import '../repositories/rebuild_heatmap_repository.dart';

/// Formatter contract implemented by data exporters without coupling domain to I/O.
abstract interface class HeatmapReportFormatter {
  String formatJson(HeatmapSnapshot snapshot);

  String formatConsole(
    HeatmapSnapshot snapshot, {
    required HeatmapReportLabels labels,
  });
}

/// Produces structured JSON or sorted top-offender console output.
final class ExportHeatmapReportUseCase {
  const ExportHeatmapReportUseCase({
    required this._repository,
    required this._formatter,
  });

  final RebuildHeatmapRepository _repository;
  final HeatmapReportFormatter _formatter;

  String exportJson() => _formatter.formatJson(_repository.getSnapshot());

  String exportConsole({required HeatmapReportLabels labels}) {
    return _formatter.formatConsole(_repository.getSnapshot(), labels: labels);
  }
}
