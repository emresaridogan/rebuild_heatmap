import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Phase-safe [OverlayEntry] lifecycle manager preventing build-phase mutations.
final class OverlayEntryLifecycle {
  OverlayEntryLifecycle();

  final List<OverlayEntry> _entriesToDispose = <OverlayEntry>[];
  OverlayState? _overlayState;
  OverlayEntry? _activeEntry;
  WidgetBuilder? _pendingBuilder;

  bool _pendingInsert = false;
  bool _pendingRemove = false;
  bool _pendingMarkDirty = false;
  bool _postFrameScheduled = false;
  bool _isDisposed = false;
  VoidCallback? _pendingNotify;

  bool get hasEntryOrPending => _activeEntry != null || _pendingInsert;
  bool get hasActiveEntry => _activeEntry != null;
  bool get hasOverlay => _overlayState != null;

  bool get isSafePhase {
    final phase = SchedulerBinding.instance.schedulerPhase;
    return phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks;
  }

  void setOverlay(OverlayState? overlay) {
    if (_isDisposed) return;
    _overlayState = overlay;
  }

  bool matchesOverlay(OverlayState overlay) => identical(_overlayState, overlay);

  void requestInsert(WidgetBuilder builder) {
    if (_isDisposed || _activeEntry != null || _overlayState == null) return;
    _pendingBuilder = builder;
    if (isSafePhase) {
      _pendingInsert = false;
      _pendingRemove = false;
      _insertNow();
    } else {
      _pendingRemove = false;
      _pendingInsert = true;
      _scheduleFlush();
    }
  }

  void requestMarkDirty() {
    final entry = _activeEntry;
    if (_isDisposed || entry == null) return;
    if (isSafePhase) {
      if (entry.mounted) {
        entry.markNeedsBuild();
      }
    } else {
      _pendingMarkDirty = true;
      _scheduleFlush();
    }
  }

  void requestRemove() {
    _pendingInsert = false;
    _pendingMarkDirty = false;
    final entry = _activeEntry;
    if (entry == null) return;
    _activeEntry = null;
    if (isSafePhase) {
      _disposeEntryNow(entry);
    } else {
      _entriesToDispose.add(entry);
      _pendingRemove = true;
      _scheduleFlush();
    }
  }

  void requestNotify(VoidCallback callback) {
    if (_isDisposed) return;
    if (isSafePhase) {
      callback();
    } else {
      _pendingNotify = callback;
      _scheduleFlush();
    }
  }

  void _scheduleFlush() {
    if (_postFrameScheduled) return;
    _postFrameScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _flush());
  }

  void _flush() {
    _postFrameScheduled = false;
    _drainDisposalQueue();
    if (_isDisposed) return;

    if (_pendingRemove) {
      _pendingRemove = false;
      _pendingInsert = false;
      _pendingMarkDirty = false;
      final current = _activeEntry;
      _activeEntry = null;
      if (current != null) {
        _disposeEntryNow(current);
      }
    } else if (_pendingInsert && _activeEntry == null) {
      _pendingInsert = false;
      _pendingMarkDirty = false;
      _insertNow();
    } else if (_pendingMarkDirty) {
      _pendingMarkDirty = false;
      final entry = _activeEntry;
      if (entry != null && entry.mounted) {
        entry.markNeedsBuild();
      }
    }

    final notify = _pendingNotify;
    _pendingNotify = null;
    notify?.call();
  }

  void _insertNow() {
    final overlay = _overlayState;
    final builder = _pendingBuilder;
    if (_isDisposed ||
        _activeEntry != null ||
        overlay == null ||
        !overlay.mounted ||
        builder == null) {
      return;
    }
    final entry = OverlayEntry(builder: builder);
    _activeEntry = entry;
    overlay.insert(entry);
  }

  void _drainDisposalQueue() {
    if (_entriesToDispose.isEmpty) return;
    final stale = List<OverlayEntry>.of(_entriesToDispose);
    _entriesToDispose.clear();
    for (final entry in stale) {
      _disposeEntryNow(entry);
    }
  }

  void _disposeEntryNow(OverlayEntry entry) {
    if (entry.mounted) {
      entry.remove();
    }
    entry.dispose();
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _pendingInsert = false;
    _pendingRemove = false;
    _pendingMarkDirty = false;
    _pendingBuilder = null;
    _pendingNotify = null;
    _overlayState = null;

    final current = _activeEntry;
    _activeEntry = null;
    if (current != null) {
      _entriesToDispose.add(current);
    }
    if (_entriesToDispose.isEmpty) return;

    if (isSafePhase) {
      _drainDisposalQueue();
    } else {
      final pending = List<OverlayEntry>.of(_entriesToDispose);
      _entriesToDispose.clear();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        for (final entry in pending) {
          _disposeEntryNow(entry);
        }
      });
    }
  }
}
