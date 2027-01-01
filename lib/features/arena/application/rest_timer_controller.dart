import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Rest countdown in seconds. Starts when a set is marked done.
final restTimerProvider =
    NotifierProvider.autoDispose<RestTimerController, int>(
      RestTimerController.new,
    );

class RestTimerController extends Notifier<int> {
  static const int defaultSeconds = 90;
  static const int bonusSeconds = 15;

  Timer? _timer;

  @override
  int build() {
    ref.onDispose(_cancel);
    return 0;
  }

  bool get isRunning => state > 0;

  void start({int seconds = defaultSeconds}) {
    _cancel();
    state = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state <= 1) {
        _cancel();
        state = 0;
      } else {
        state = state - 1;
      }
    });
  }

  void addTime() {
    if (state <= 0) return;
    state = state + bonusSeconds;
  }

  void stop() {
    _cancel();
    state = 0;
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Formats seconds as `mm:ss`.
String formatRestTime(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${rest.toString().padLeft(2, '0')}';
}
