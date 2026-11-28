import 'package:flutter/widgets.dart';

/// Screen coordinates for a tracked widget badge inside [HeatmapOverlayLayer].
@immutable
final class HeatmapOverlayAnchor {
  const HeatmapOverlayAnchor({
    required this.widgetKey,
    required this.bounds,
  });

  final String widgetKey;
  final Rect bounds;
}
