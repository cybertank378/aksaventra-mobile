import 'package:core_foundation/core_foundation.dart';
import 'package:test/test.dart';

/// Deterministic monotonic clock double for testing [ServerDeltaTimer]
/// without real wall-clock delays or `DateTime.now()`.
final class _FakeStopwatch implements Stopwatch {
  Duration _elapsed = Duration.zero;
  bool _running = false;

  void advance(Duration delta) {
    if (_running) {
      _elapsed += delta;
    }
  }

  @override
  Duration get elapsed => _elapsed;

  @override
  int get elapsedMicroseconds => _elapsed.inMicroseconds;

  @override
  int get elapsedMilliseconds => _elapsed.inMilliseconds;

  @override
  int get elapsedTicks => _elapsed.inMicroseconds;

  @override
  int get frequency => 1000000;

  @override
  bool get isRunning => _running;

  @override
  void reset() {
    _elapsed = Duration.zero;
  }

  @override
  void start() {
    _running = true;
  }

  @override
  void stop() {
    _running = false;
  }
}

void main() {
  group('ServerDeltaTimer', () {
    test('counts down accurately using monotonic Stopwatch regardless of device clock', () {
      // Arrange
      final stopwatch = _FakeStopwatch();
      final serverNow = DateTime.utc(2026, 12, 6, 8, 0, 0);
      final endsAt = DateTime.utc(2026, 12, 6, 9, 0, 0);
      final timer = ServerDeltaTimer.fromServerTimestamps(
        serverNow: serverNow,
        endsAt: endsAt,
        stopwatch: stopwatch,
      );

      // Act
      stopwatch.advance(const Duration(minutes: 15, seconds: 30));

      // Assert
      expect(timer.initialRemaining, const Duration(hours: 1));
      expect(timer.elapsed, const Duration(minutes: 15, seconds: 30));
      expect(timer.remaining, const Duration(minutes: 44, seconds: 30));
      expect(timer.isExpired, isFalse);
      expect(timer.isCritical(), isFalse);
    });

    test('clamps remaining duration to Duration.zero when expired', () {
      // Arrange
      final stopwatch = _FakeStopwatch();
      final timer = ServerDeltaTimer(
        initialRemaining: const Duration(minutes: 10),
        stopwatch: stopwatch,
      );

      // Act
      stopwatch.advance(const Duration(minutes: 12));

      // Assert
      expect(timer.remaining, Duration.zero);
      expect(timer.isExpired, isTrue);
      expect(timer.isCritical(), isFalse);
    });

    test('clamps negative initial duration from server timestamps to zero', () {
      // Arrange
      final stopwatch = _FakeStopwatch();
      final serverNow = DateTime.utc(2026, 12, 6, 10, 5, 0);
      final endsAt = DateTime.utc(2026, 12, 6, 10, 0, 0);

      // Act
      final timer = ServerDeltaTimer.fromServerTimestamps(
        serverNow: serverNow,
        endsAt: endsAt,
        stopwatch: stopwatch,
      );

      // Assert
      expect(timer.initialRemaining, Duration.zero);
      expect(timer.remaining, Duration.zero);
      expect(timer.isExpired, isTrue);
    });

    test('marks timer as critical when remaining is below 5-minute threshold', () {
      // Arrange
      final stopwatch = _FakeStopwatch();
      final timer = ServerDeltaTimer(
        initialRemaining: const Duration(minutes: 6),
        stopwatch: stopwatch,
      );

      // Act
      stopwatch.advance(const Duration(minutes: 1, seconds: 1));

      // Assert
      expect(timer.remaining, const Duration(minutes: 4, seconds: 59));
      expect(timer.isCritical(), isTrue);
    });

    test('resync updates baseline and resets monotonic elapsed (e.g. proctor extends time)', () {
      // Arrange
      final stopwatch = _FakeStopwatch();
      final timer = ServerDeltaTimer(
        initialRemaining: const Duration(minutes: 10),
        stopwatch: stopwatch,
      );
      stopwatch.advance(const Duration(minutes: 8));

      // Act
      timer.resync(
        serverNow: DateTime.utc(2026, 12, 6, 8, 58, 0),
        endsAt: DateTime.utc(2026, 12, 6, 9, 15, 0),
      );
      stopwatch.advance(const Duration(minutes: 2));

      // Assert
      expect(timer.initialRemaining, const Duration(minutes: 17));
      expect(timer.remaining, const Duration(minutes: 15));
      expect(timer.isExpired, isFalse);
    });

    test('stop halts countdown until resumed with start', () {
      // Arrange
      final stopwatch = _FakeStopwatch();
      final timer = ServerDeltaTimer(
        initialRemaining: const Duration(minutes: 5),
        stopwatch: stopwatch,
      );

      // Act
      stopwatch.advance(const Duration(minutes: 1));
      timer.stop();
      stopwatch.advance(const Duration(minutes: 3));
      timer.start();
      stopwatch.advance(const Duration(seconds: 30));

      // Assert
      expect(timer.remaining, const Duration(minutes: 3, seconds: 30));
    });
  });
}
