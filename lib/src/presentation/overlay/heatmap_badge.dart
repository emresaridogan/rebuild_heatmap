import 'package:flutter/material.dart';

import '../../domain/entities/heat_level.dart';
import '../../domain/entities/heatmap_labels.dart';
import '../../domain/entities/widget_rebuild_metric.dart';
import '../tokens/heatmap_tokens.dart';

/// Dual-coded, scale-safe heat badge rendered inside [HeatmapOverlayLayer].
final class HeatmapBadge extends StatelessWidget {
  const HeatmapBadge({
    super.key,
    required this.metric,
    required this.labels,
    this.tokens = const HeatmapTokens.light(),
  });

  final WidgetRebuildMetric metric;
  final HeatmapLabels labels;
  final HeatmapTokens tokens;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.paletteFor(metric.heatLevel);
    final labelText = labels.resolveBadgeText(metric);
    final iconData = _iconFor(metric.heatLevel);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: tokens.badgeMaxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(tokens.badgeRadius),
          border: Border.all(
            color: palette.border,
            width: tokens.badgeBorderWidth,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: tokens.shadowColor,
              blurRadius: tokens.badgeShadowBlur,
              offset: Offset(0, tokens.badgeShadowOffsetY),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.badgeHorizontalPadding,
            vertical: tokens.badgeVerticalPadding,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  iconData,
                  size: tokens.badgeIconSize,
                  color: palette.foreground,
                ),
                SizedBox(width: tokens.badgeItemGap),
                Text(
                  labelText,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: palette.foreground,
                    fontSize: tokens.badgeFontSize,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(HeatLevel level) {
    return switch (level) {
      HeatLevel.cool => Icons.check_circle_outline,
      HeatLevel.warm => Icons.speed_outlined,
      HeatLevel.hot => Icons.local_fire_department_outlined,
      HeatLevel.critical => Icons.warning_amber_rounded,
    };
  }
}
