import 'package:flutter/widgets.dart';

import '../../domain/entities/heat_level.dart';

/// Color triplet for a single [HeatLevel] badge (dual-coded bg, fg, border).
@immutable
final class HeatLevelPalette {
  const HeatLevelPalette({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;
}

/// Visual tokens for [rebuild_heatmap] overlay and badges (Light & Dark calibrated).
@immutable
final class HeatmapTokens {
  const HeatmapTokens({
    required this.cool,
    required this.warm,
    required this.hot,
    required this.critical,
    required this.shadowColor,
    this.badgeMaxWidth = 180.0,
    this.badgeHorizontalPadding = 8.0,
    this.badgeVerticalPadding = 4.0,
    this.badgeRadius = 999.0,
    this.badgeBorderWidth = 1.0,
    this.badgeFontSize = 12.0,
    this.badgeIconSize = 14.0,
    this.badgeItemGap = 4.0,
    this.badgeShadowBlur = 6.0,
    this.badgeShadowOffsetY = 2.0,
    this.screenEdgeMargin = 8.0,
    this.estimatedBadgeHeight = 28.0,
  });

  const HeatmapTokens.light()
      : cool = const HeatLevelPalette(
          background: Color(0xFFE8F5EE),
          foreground: Color(0xFF09522E),
          border: Color(0xFF15803D),
        ),
        warm = const HeatLevelPalette(
          background: Color(0xFFFEF3DC),
          foreground: Color(0xFF6B3B00),
          border: Color(0xFFB45309),
        ),
        hot = const HeatLevelPalette(
          background: Color(0xFFFEEAE0),
          foreground: Color(0xFF8A2C0A),
          border: Color(0xFFC2410C),
        ),
        critical = const HeatLevelPalette(
          background: Color(0xFFFDECEC),
          foreground: Color(0xFF891419),
          border: Color(0xFFC4242B),
        ),
        shadowColor = const Color(0x1F11161F),
        badgeMaxWidth = 180.0,
        badgeHorizontalPadding = 8.0,
        badgeVerticalPadding = 4.0,
        badgeRadius = 999.0,
        badgeBorderWidth = 1.0,
        badgeFontSize = 12.0,
        badgeIconSize = 14.0,
        badgeItemGap = 4.0,
        badgeShadowBlur = 6.0,
        badgeShadowOffsetY = 2.0,
        screenEdgeMargin = 8.0,
        estimatedBadgeHeight = 28.0;

  const HeatmapTokens.dark()
      : cool = const HeatLevelPalette(
          background: Color(0xFF102A1D),
          foreground: Color(0xFF9AE6B4),
          border: Color(0xFF34D399),
        ),
        warm = const HeatLevelPalette(
          background: Color(0xFF352408),
          foreground: Color(0xFFFDE68A),
          border: Color(0xFFF59E0B),
        ),
        hot = const HeatLevelPalette(
          background: Color(0xFF3B1D0E),
          foreground: Color(0xFFFDBA74),
          border: Color(0xFFFB923C),
        ),
        critical = const HeatLevelPalette(
          background: Color(0xFF3F1316),
          foreground: Color(0xFFFCA5A5),
          border: Color(0xFFF87171),
        ),
        shadowColor = const Color(0x59000000),
        badgeMaxWidth = 180.0,
        badgeHorizontalPadding = 8.0,
        badgeVerticalPadding = 4.0,
        badgeRadius = 999.0,
        badgeBorderWidth = 1.0,
        badgeFontSize = 12.0,
        badgeIconSize = 14.0,
        badgeItemGap = 4.0,
        badgeShadowBlur = 6.0,
        badgeShadowOffsetY = 2.0,
        screenEdgeMargin = 8.0,
        estimatedBadgeHeight = 28.0;

  final HeatLevelPalette cool;
  final HeatLevelPalette warm;
  final HeatLevelPalette hot;
  final HeatLevelPalette critical;
  final Color shadowColor;
  final double badgeMaxWidth;
  final double badgeHorizontalPadding;
  final double badgeVerticalPadding;
  final double badgeRadius;
  final double badgeBorderWidth;
  final double badgeFontSize;
  final double badgeIconSize;
  final double badgeItemGap;
  final double badgeShadowBlur;
  final double badgeShadowOffsetY;
  final double screenEdgeMargin;
  final double estimatedBadgeHeight;

  HeatLevelPalette paletteFor(HeatLevel level) {
    return switch (level) {
      HeatLevel.cool => cool,
      HeatLevel.warm => warm,
      HeatLevel.hot => hot,
      HeatLevel.critical => critical,
    };
  }
}
