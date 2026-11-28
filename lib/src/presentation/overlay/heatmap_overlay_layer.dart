import 'package:flutter/widgets.dart';

import '../../domain/entities/heatmap_labels.dart';
import '../../domain/entities/widget_rebuild_metric.dart';
import '../tokens/heatmap_tokens.dart';
import 'heatmap_badge.dart';
import 'heatmap_overlay_anchor.dart';

/// Inherited marker allowing O(1) filtering of overlay widgets in [AutoRebuildTreeHook].
final class HeatmapOverlayMarker extends InheritedWidget {
  const HeatmapOverlayMarker({
    super.key,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant HeatmapOverlayMarker oldWidget) => false;
}

/// Non-blocking, safe-area clamped overlay layer displaying live [HeatmapBadge]s.
final class HeatmapOverlayLayer extends StatelessWidget {
  const HeatmapOverlayLayer({
    super.key,
    required this.anchors,
    required this.metricsByKey,
    required this.labels,
    this.tokens = const HeatmapTokens.light(),
  });

  final List<HeatmapOverlayAnchor> anchors;
  final Map<String, WidgetRebuildMetric> metricsByKey;
  final HeatmapLabels labels;
  final HeatmapTokens tokens;

  @override
  Widget build(BuildContext context) {
    if (anchors.isEmpty) {
      return const HeatmapOverlayMarker(
        child: SizedBox.shrink(),
      );
    }

    final screenSize = MediaQuery.sizeOf(context);
    final safePadding = MediaQuery.paddingOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);
    final scaledBadgeHeight = tokens.estimatedBadgeHeight * textScale;
    final minX = safePadding.left + tokens.screenEdgeMargin;
    final maxX = (screenSize.width -
            safePadding.right -
            tokens.badgeMaxWidth -
            tokens.screenEdgeMargin)
        .clamp(minX, screenSize.width);
    final minY = safePadding.top + tokens.screenEdgeMargin;
    final maxY = (screenSize.height -
            safePadding.bottom -
            scaledBadgeHeight -
            tokens.screenEdgeMargin)
        .clamp(minY, screenSize.height);

    return HeatmapOverlayMarker(
      child: IgnorePointer(
        ignoring: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            for (final anchor in anchors)
              if (metricsByKey[anchor.widgetKey] case final metric?)
                Positioned(
                  left: (anchor.bounds.right - tokens.badgeMaxWidth * 0.5)
                      .clamp(minX, maxX),
                  top: anchor.bounds.top.clamp(minY, maxY),
                  child: HeatmapBadge(
                    metric: metric,
                    labels: labels,
                    tokens: tokens,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
