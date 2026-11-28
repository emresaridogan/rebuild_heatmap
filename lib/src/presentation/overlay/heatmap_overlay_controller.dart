import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../domain/constants/heatmap_limits.dart';
import '../../domain/entities/heatmap_labels.dart';
import '../../domain/entities/heatmap_mode.dart';
import '../../domain/entities/heatmap_snapshot.dart';
import '../../domain/entities/widget_rebuild_metric.dart';
import '../../domain/repositories/rebuild_heatmap_repository.dart';
import '../tokens/heatmap_tokens.dart';
import 'heatmap_overlay_anchor.dart';
import 'heatmap_overlay_layer.dart';
import 'overlay_entry_lifecycle.dart';

/// Manages [OverlayEntry] lifecycle, throttling, and phase-safe updates for badges.
final class HeatmapOverlayController extends ChangeNotifier {
  HeatmapOverlayController({
    required this._repository,
    required this._labels,
    this._tokens = const HeatmapTokens.light(),
    int throttleMs = HeatmapLimits.overlayThrottleMs,
  }) : _throttleDuration = Duration(milliseconds: math.max(16, throttleMs)) {
    _snapshotSub = _repository.watchSnapshot().listen(_onSnapshotChanged);
  }

  final RebuildHeatmapRepository _repository;
  final Duration _throttleDuration;
  final Map<String, HeatmapOverlayAnchor> _anchors =
      <String, HeatmapOverlayAnchor>{};
  final OverlayEntryLifecycle _lifecycle = OverlayEntryLifecycle();

  StreamSubscription<HeatmapSnapshot>? _snapshotSub;
  HeatmapLabels _labels;
  HeatmapTokens _tokens;
  Timer? _throttleTimer;

  bool _hostVisible = true;
  bool _pendingRebuild = false;
  bool _isDisposed = false;

  bool get isAttached => _lifecycle.hasOverlay && _lifecycle.hasActiveEntry;
  bool get hostVisible => _hostVisible;
  HeatmapMode get mode => _repository.currentMode;

  bool get _shouldShowOverlay =>
      !_isDisposed &&
      _hostVisible &&
      _lifecycle.hasOverlay &&
      _repository.currentMode == HeatmapMode.inspector;

  void attach(OverlayState overlayState) {
    if (_isDisposed) return;
    if (_lifecycle.matchesOverlay(overlayState) &&
        _lifecycle.hasEntryOrPending) {
      return;
    }
    detach();
    _lifecycle.setOverlay(overlayState);
    if (_shouldShowOverlay) {
      _lifecycle.requestInsert(_buildOverlayLayer);
    }
  }

  void detach() {
    _cancelThrottle();
    _lifecycle.requestRemove();
    _lifecycle.setOverlay(null);
  }

  void setHostVisible(bool visible) {
    if (_isDisposed || _hostVisible == visible) return;
    _hostVisible = visible;
    if (!visible) {
      _cancelThrottle();
      _lifecycle.requestRemove();
    } else if (_shouldShowOverlay) {
      if (!_lifecycle.hasActiveEntry) {
        _lifecycle.requestInsert(_buildOverlayLayer);
      } else {
        _scheduleOverlayMarkNeedsBuild();
      }
    }
    _lifecycle.requestNotify(_safeNotify);
  }

  void updateLabels(HeatmapLabels labels) {
    if (_isDisposed) return;
    _labels = labels;
    _scheduleOverlayMarkNeedsBuild();
  }

  void updateTokens(HeatmapTokens tokens) {
    if (_isDisposed) return;
    _tokens = tokens;
    _scheduleOverlayMarkNeedsBuild();
  }

  void syncMode(HeatmapMode mode) {
    if (_isDisposed) return;
    if (mode == HeatmapMode.silentProduction) {
      _cancelThrottle();
      _anchors.clear();
      _lifecycle.requestRemove();
      _lifecycle.requestNotify(_safeNotify);
      return;
    }
    if (_shouldShowOverlay) {
      if (!_lifecycle.hasActiveEntry) {
        _lifecycle.requestInsert(_buildOverlayLayer);
      } else {
        _scheduleOverlayMarkNeedsBuild();
      }
    }
    _lifecycle.requestNotify(_safeNotify);
  }

  void updateAnchor(String widgetKey, Rect bounds) {
    if (_isDisposed ||
        !_hostVisible ||
        _repository.currentMode != HeatmapMode.inspector) {
      return;
    }
    final previous = _anchors[widgetKey];
    if (previous != null && previous.bounds == bounds) {
      return;
    }
    _anchors[widgetKey] = HeatmapOverlayAnchor(
      widgetKey: widgetKey,
      bounds: bounds,
    );
    _scheduleOverlayMarkNeedsBuild();
  }

  void removeAnchor(String widgetKey) {
    if (_isDisposed) return;
    if (_anchors.remove(widgetKey) != null) {
      _scheduleOverlayMarkNeedsBuild();
    }
  }

  void clear() {
    if (_isDisposed) return;
    _anchors.clear();
    _scheduleOverlayMarkNeedsBuild();
  }

  void _onSnapshotChanged(HeatmapSnapshot snapshot) {
    if (_isDisposed) return;
    if (snapshot.mode == HeatmapMode.silentProduction || !_hostVisible) {
      if (snapshot.mode == HeatmapMode.silentProduction) {
        _anchors.clear();
      }
      _lifecycle.requestRemove();
      return;
    }
    if (_shouldShowOverlay && !_lifecycle.hasActiveEntry) {
      _lifecycle.requestInsert(_buildOverlayLayer);
    } else {
      _scheduleOverlayMarkNeedsBuild();
    }
  }

  void _scheduleOverlayMarkNeedsBuild() {
    if (_isDisposed || !_hostVisible || !_lifecycle.hasActiveEntry) return;
    if (_throttleTimer?.isActive == true) {
      _pendingRebuild = true;
      return;
    }
    _lifecycle.requestMarkDirty();
    _throttleTimer = Timer(_throttleDuration, () {
      if (_isDisposed) return;
      if (_pendingRebuild) {
        _pendingRebuild = false;
        _lifecycle.requestMarkDirty();
      }
    });
  }

  void _cancelThrottle() {
    _throttleTimer?.cancel();
    _throttleTimer = null;
    _pendingRebuild = false;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Widget _buildOverlayLayer(BuildContext context) {
    if (_isDisposed ||
        !_hostVisible ||
        _repository.currentMode != HeatmapMode.inspector) {
      return const HeatmapOverlayMarker(child: SizedBox.shrink());
    }
    final snapshot = _repository.getSnapshot();
    final metricsByKey = <String, WidgetRebuildMetric>{
      for (final metric in snapshot.metrics) metric.widgetKey: metric,
    };
    return HeatmapOverlayLayer(
      anchors: List<HeatmapOverlayAnchor>.unmodifiable(_anchors.values),
      metricsByKey: metricsByKey,
      labels: _labels,
      tokens: _tokens,
    );
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _cancelThrottle();
    unawaited(_snapshotSub?.cancel());
    _snapshotSub = null;
    _anchors.clear();
    _lifecycle.dispose();
    super.dispose();
  }
}
