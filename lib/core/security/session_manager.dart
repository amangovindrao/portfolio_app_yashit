import 'dart:async';

import 'package:flutter/foundation.dart';

/// Tracks user activity and emits an event when the session idle-timeout is
/// exceeded, enabling auto-logout. Wire [registerActivity] to global pointer /
/// keyboard events and listen to [onTimeout] at the app shell.
class SessionManager {
  SessionManager({required this.timeout});

  final Duration timeout;
  final _controller = StreamController<void>.broadcast();
  Timer? _timer;

  Stream<void> get onTimeout => _controller.stream;

  void start() => _restart();

  void registerActivity() => _restart();

  void _restart() {
    _timer?.cancel();
    _timer = Timer(timeout, () {
      if (!_controller.isClosed) _controller.add(null);
    });
  }

  void stop() => _timer?.cancel();

  @mustCallSuper
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
