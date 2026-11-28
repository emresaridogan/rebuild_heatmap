import 'package:flutter/widgets.dart';

import '../../domain/entities/heatmap_mode.dart';
import '../../domain/entities/widget_rebuild_metric.dart';
import '../../domain/repositories/rebuild_heatmap_repository.dart';
import '../overlay/heatmap_overlay_controller.dart';

/// Deterministic rebuild tracker working across debug, profile, and release builds.
final class RebuildTracker extends StatefulWidget {
  const RebuildTracker({
    super.key,
    required this.widgetKey,
    required this.widgetName,
    required this.repository,
    required this.child,
    this.overlayController,
  });

  final String widgetKey;
  final String widgetName;
  final RebuildHeatmapRepository repository;
  final HeatmapOverlayController? overlayController;
  final Widget child;

  @override
  State<RebuildTracker> createState() => _RebuildTrackerState();
}

class _RebuildTrackerState extends State<RebuildTracker> {
  bool _anchorScheduled = false;

  @override
  void dispose() {
    widget.overlayController?.removeAnchor(widget.widgetKey);
    super.dispose();
  }

  void _scheduleAnchorUpdate() {
    if (_anchorScheduled || widget.overlayController == null) return;
    _anchorScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _anchorScheduled = false;
      if (!mounted) return;
      if (widget.repository.currentMode != HeatmapMode.inspector) return;
      final renderObj = context.findRenderObject();
      if (renderObj is RenderBox && renderObj.hasSize && renderObj.attached) {
        final origin = renderObj.localToGlobal(Offset.zero);
        widget.overlayController?.updateAnchor(
          widget.widgetKey,
          origin & renderObj.size,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    widget.repository.recordRebuild(
      widgetKey: widget.widgetKey,
      widgetName: widget.widgetName,
      source: RebuildSource.explicitTracker,
    );

    // Silent production path: zero OverlayEntry, zero layout read, zero callbacks.
    if (widget.repository.currentMode == HeatmapMode.inspector &&
        widget.overlayController != null) {
      _scheduleAnchorUpdate();
    }

    return widget.child;
  }
}
