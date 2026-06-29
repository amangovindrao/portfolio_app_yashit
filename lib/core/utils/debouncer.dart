import 'dart:async';

import 'package:flutter/foundation.dart';

/// Collapses bursts of calls into a single trailing invocation. Used for search
/// inputs, autosave, and other high-frequency events.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 350)});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}
