/// Operating mode for [rebuild_heatmap].
enum HeatmapMode {
  /// Shows throttled live overlay badges and enables optional tree hook.
  inspector,

  /// Zero overlay entries and zero layout reads; <1ms silent counter tracking.
  silentProduction,
}
