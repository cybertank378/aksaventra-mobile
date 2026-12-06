/// Anti-tampering exam countdown timer backed by a monotonic [Stopwatch].
///
/// Never relies on `DateTime.now()`, so changing the device wall clock cannot
/// extend or shorten the remaining exam duration.
final class ServerDeltaTimer {
  /// Creates a timer starting immediately with [initialRemaining].
  ///
  /// Negative durations are clamped to [Duration.zero].
  ServerDeltaTimer({
    required Duration initialRemaining,
    Stopwatch? stopwatch,
  })  : _initialRemaining =
            initialRemaining.isNegative ? Duration.zero : initialRemaining,
        _stopwatch = stopwatch ?? Stopwatch() {
    _stopwatch.start();
  }

  /// Creates a timer from server-authoritative timestamps.
  factory ServerDeltaTimer.fromServerTimestamps({
    required DateTime serverNow,
    required DateTime endsAt,
    Stopwatch? stopwatch,
  }) {
    return ServerDeltaTimer(
      initialRemaining: endsAt.difference(serverNow),
      stopwatch: stopwatch,
    );
  }

  Duration _initialRemaining;
  final Stopwatch _stopwatch;

  /// Baseline remaining duration from the last server synchronization.
  Duration get initialRemaining => _initialRemaining;

  /// Monotonic elapsed duration since the last start/resync.
  Duration get elapsed => _stopwatch.elapsed;

  /// Remaining exam duration, clamped to [Duration.zero].
  Duration get remaining {
    final diff = _initialRemaining - _stopwatch.elapsed;
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Whether the countdown has reached zero.
  bool get isExpired => remaining <= Duration.zero;

  /// Whether the timer is still active and below [threshold] (default 5 min).
  bool isCritical({Duration threshold = const Duration(minutes: 5)}) =>
      !isExpired && remaining < threshold;

  /// Resynchronizes the baseline from updated server timestamps
  /// (for example, when a proctor extends exam time).
  void resync({
    required DateTime serverNow,
    required DateTime endsAt,
  }) {
    final nextRemaining = endsAt.difference(serverNow);
    _initialRemaining =
        nextRemaining.isNegative ? Duration.zero : nextRemaining;
    _stopwatch
      ..reset()
      ..start();
  }

  /// Pauses the monotonic stopwatch.
  void stop() => _stopwatch.stop();

  /// Resumes the monotonic stopwatch.
  void start() => _stopwatch.start();
}
