import 'dart:collection';

import 'package:dialer_lib/src/platform/services.dart';

/// A small log kept in memory for the diagnostics report.
///
/// Rules (plan, 9): never a contact's name or number, never what was heard
/// or typed. Messages are fixed texts with error types and counts only.
/// Bounded, so it cannot grow without end.
class AppLog {
  AppLog(this._clock);

  static const int capacity = 200;

  final Clock _clock;
  final Queue<String> _lines = Queue();

  void info(String message) => _add('I', message);
  void warn(String message) => _add('W', message);

  void _add(String level, String message) {
    final time = _clock.nowUtc().toIso8601String().substring(0, 19);
    _lines.addLast('$time $level $message');
    while (_lines.length > capacity) {
      _lines.removeFirst();
    }
  }

  List<String> get lines => List.unmodifiable(_lines);
}
