import 'dart:async';

import 'package:flutter/foundation.dart';

import 'photo_source.dart';

/// Serializes native operations, including interruptions from permission dialogs.
class CaptureSession extends ChangeNotifier {
  CaptureSession(this.source, {this.review});

  final PhotoSource source;
  PhotoDraft? review;
  LensInfo? lens;
  PhotoIssue? problem;
  PhotoIssue? notice;
  bool flashOn = false;
  bool busy = false;
  bool _front = false;
  bool _active = true;
  bool _closed = false;
  bool _reopen = false;
  bool _returningFromSettings = false;
  bool get live => lens != null && _active && review == null;
  bool get canAct => !busy && _active && !_closed;

  Future<void> _release() async {
    lens = null;
    flashOn = false;
    try {
      await source.release();
    } catch (_) {
      // Even a failed native controller must no longer be displayed.
    }
  }

  Future<void> _open() async {
    if (!_active || _closed || review != null) return;
    _reopen = false;
    problem = null;
    try {
      final next = await source.open(front: _front);
      lens = next;
      _front = next.front;
    } catch (e) {
      await _release();
      problem = e is PhotoIssue ? e : PhotoIssue.camera;
    }
  }

  Future<void> _perform(
    Future<void> Function() operation,
    PhotoIssue failure,
  ) async {
    if (!canAct) return;
    busy = true;
    notice = null;
    notifyListeners();
    try {
      await operation();
    } catch (e) {
      notice = e is PhotoIssue ? e : failure;
    } finally {
      if (_closed || !_active || review != null || _reopen) {
        await _release();
      }
      if (_active &&
          !_closed &&
          review == null &&
          problem == null &&
          lens == null) {
        await _open();
      }
      if (_closed || !_active) await _release();
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<void> start() => _perform(() async {
    if (review != null) return;
    await _release();
    await _open();
  }, PhotoIssue.camera);

  Future<void> switchLens() => _perform(() async {
    if (!live || !lens!.canSwitch) return;
    _front = !lens!.front;
    await _release();
    await _open();
  }, PhotoIssue.camera);

  Future<void> toggleFlash() => _perform(() async {
    if (!live || !lens!.canFlash) return;
    await source.flash(!flashOn);
    flashOn = !flashOn;
  }, PhotoIssue.flash);

  Future<void> capture() => _perform(() async {
    if (!live) return;
    final shot = await source.capture();
    if (!_closed) review = shot;
  }, PhotoIssue.capture);

  Future<void> gallery() => _perform(() async {
    await _release();
    if (_closed || !_active) return;
    final picked = await source.pick();
    if (!_closed && picked != null) {
      review = picked;
      problem = null;
    }
  }, PhotoIssue.gallery);

  Future<void> retake() => _perform(() async {
    review = null;
    await _open();
  }, PhotoIssue.camera);

  Future<void> settings() => _perform(() async {
    _returningFromSettings = true;
    try {
      await source.settings();
    } catch (_) {
      _returningFromSettings = false;
      rethrow;
    }
  }, PhotoIssue.settings);

  void setActive(bool value) {
    if (_closed || value == _active) return;
    _active = value;
    if (!value) {
      _reopen = lens != null;
      if (!busy && lens != null) {
        busy = true;
        unawaited(_suspend());
      }
    } else {
      if (_returningFromSettings) {
        problem = null;
        _returningFromSettings = false;
      }
      if (!busy && review == null && problem == null && lens == null) {
        unawaited(start());
      }
    }
    notifyListeners();
  }

  Future<void> _suspend() async {
    await _release();
    busy = false;
    if (_closed) return;
    if (_active && review == null && problem == null) {
      await start();
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    review = null;
    if (!busy) unawaited(_release());
    super.dispose();
  }
}
