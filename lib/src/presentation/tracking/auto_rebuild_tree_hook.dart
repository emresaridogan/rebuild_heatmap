import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/heatmap_mode.dart';
import '../../domain/entities/widget_rebuild_metric.dart';
import '../../domain/repositories/rebuild_heatmap_repository.dart';
import '../overlay/heatmap_badge.dart';
import '../overlay/heatmap_overlay_layer.dart';
import 'rebuild_tracker.dart';

/// Chains `debugOnRebuildDirtyWidget` in inspector debug/profile builds.
final class AutoRebuildTreeHook {
  AutoRebuildTreeHook({
    required this._repository,
    this.autoKeyPrefix = 'auto:',
  });

  final RebuildHeatmapRepository _repository;
  final String autoKeyPrefix;

  RebuildDirtyWidgetCallback? _previousCallback;
  bool _isAttached = false;
  bool _isDisposed = false;

  bool get isAttached => _isAttached;

  /// Attaches tree hook only in [HeatmapMode.inspector] under debug/profile mode.
  void attach() {
    if (_isDisposed || _isAttached) return;
    if (!(kDebugMode || kProfileMode)) return;
    if (_repository.currentMode != HeatmapMode.inspector) return;

    _previousCallback = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = _handleDirtyWidgetRebuild;
    _isAttached = true;
  }

  /// Detaches and restores the exact previous [debugOnRebuildDirtyWidget] callback.
  void detach() {
    if (!_isAttached) return;
    if (kDebugMode || kProfileMode) {
      debugOnRebuildDirtyWidget = _previousCallback;
    }
    _previousCallback = null;
    _isAttached = false;
  }

  void sync({
    required bool enabled,
    required HeatmapMode mode,
  }) {
    if (_isDisposed) return;
    if (enabled && mode == HeatmapMode.inspector && (kDebugMode || kProfileMode)) {
      attach();
    } else {
      detach();
    }
  }

  void _handleDirtyWidgetRebuild(Element element, bool builtOnce) {
    _previousCallback?.call(element, builtOnce);

    if (_isDisposed ||
        !_isAttached ||
        _repository.currentMode != HeatmapMode.inspector) {
      return;
    }

    final widget = element.widget;
    if (widget is HeatmapOverlayMarker ||
        widget is HeatmapOverlayLayer ||
        widget is HeatmapBadge ||
        widget is RebuildTracker ||
        element.getElementForInheritedWidgetOfExactType<HeatmapOverlayMarker>() !=
            null) {
      return;
    }

    final typeName = widget.runtimeType.toString();
    _repository.recordRebuild(
      widgetKey: '$autoKeyPrefix$typeName',
      widgetName: typeName,
      source: RebuildSource.autoTree,
    );
  }

  void dispose() {
    if (_isDisposed) return;
    detach();
    _isDisposed = true;
  }
}
