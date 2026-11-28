import 'heat_level.dart';

/// Origin of a recorded widget rebuild event.
enum RebuildSource {
  autoTree,
  explicitTracker,
}

/// Immutable rebuild counter metric for an individual tracked widget.
final class WidgetRebuildMetric {
  const WidgetRebuildMetric({
    required this.widgetKey,
    required this.widgetName,
    required this.count,
    required this.lastRebuildMs,
    required this.heatLevel,
    required this.source,
  });

  final String widgetKey;
  final String widgetName;
  final int count;
  final double lastRebuildMs;
  final HeatLevel heatLevel;
  final RebuildSource source;

  WidgetRebuildMetric copyWith({
    String? widgetKey,
    String? widgetName,
    int? count,
    double? lastRebuildMs,
    HeatLevel? heatLevel,
    RebuildSource? source,
  }) {
    return WidgetRebuildMetric(
      widgetKey: widgetKey ?? this.widgetKey,
      widgetName: widgetName ?? this.widgetName,
      count: count ?? this.count,
      lastRebuildMs: lastRebuildMs ?? this.lastRebuildMs,
      heatLevel: heatLevel ?? this.heatLevel,
      source: source ?? this.source,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WidgetRebuildMetric &&
        other.widgetKey == widgetKey &&
        other.widgetName == widgetName &&
        other.count == count &&
        other.lastRebuildMs == lastRebuildMs &&
        other.heatLevel == heatLevel &&
        other.source == source;
  }

  @override
  int get hashCode => Object.hash(
        widgetKey,
        widgetName,
        count,
        lastRebuildMs,
        heatLevel,
        source,
      );
}
