import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/throw_detection.dart';

final DateTime _start = DateTime(2026, 10, 29);

GyroscopeReading _at(int ms, {double x = 0, double y = 0, double z = 0}) =>
    GyroscopeReading(
      x: x,
      y: y,
      z: z,
      timestamp: _start.add(Duration(milliseconds: ms)),
    );

DetectionStatus _statusOf(List<GyroscopeReading> readings) =>
    ThrowDetection.evaluateSwing(readings).status;

void main() {
  group('evaluateSwing detects', () {
    test('a throw on z, screen facing the leg', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(700, z: -10),
      ]);

      expect(detection.status, DetectionStatus.detected);
      expect(detection.speed, 10);
    });

    test('a throw on x, screen up', () {
      expect(
        _statusOf([_at(0, x: -4.8), _at(540, x: 6.3)]),
        DetectionStatus.detected,
      );
    });

    test('a throw on a diagonal axis', () {
      expect(
        _statusOf([_at(0, x: -3, z: -3), _at(600, x: 5, z: 5)]),
        DetectionStatus.detected,
      );
    });

    test('a throw with the other hand, signs flipped', () {
      expect(
        _statusOf([_at(0, z: -5), _at(700, z: 10)]),
        DetectionStatus.detected,
      );
    });

    test('a backswing exactly at the threshold', () {
      expect(
        _statusOf([_at(0, z: backswingThreshold), _at(700, z: -10)]),
        DetectionStatus.detected,
      );
    });

    test('a forward swing exactly at the threshold', () {
      expect(
        _statusOf([
          _at(0, z: backswingThreshold),
          _at(700, z: -forwardThreshold),
        ]),
        DetectionStatus.detected,
      );
    });

    test('a forward peak exactly at the end of the window', () {
      expect(
        _statusOf([_at(0, z: 5), _at(swingWindow.inMilliseconds, z: -10)]),
        DetectionStatus.detected,
      );
    });

    test('with the speed at the peak of the forward swing', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(600, z: -6),
        _at(620, z: -9),
        _at(640, z: -7),
      ]);

      expect(detection.speed, 9);
    });
  });

  group('evaluateSwing with a wrist turn or a fidget', () {
    test('ignores a wrist turn faster than the swing', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(600, z: -9),
        _at(620, y: -20, z: -8),
      ]);

      expect(detection.status, DetectionStatus.detected);
      expect(detection.speed, 9);
    });

    test('skips a fidget before the throw', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, x: 6),
        _at(2000, z: 5),
        _at(2700, z: -10),
      ]);

      expect(detection.status, DetectionStatus.detected);
      expect(detection.speed, 10);
    });
  });

  group('evaluateSwing does not detect', () {
    test('no readings, with no speed', () {
      final detection = ThrowDetection.evaluateSwing([]);

      expect(detection.status, DetectionStatus.notDetected);
      expect(detection.speed, 0);
    });

    test('a tilt to flat, a turn with no backswing', () {
      expect(
        _statusOf([_at(0, x: 1), _at(500, x: 5.3, y: 7.6)]),
        DetectionStatus.notDetected,
      );
    });

    test('a backswing just below the threshold', () {
      expect(
        _statusOf([_at(0, z: backswingThreshold - 0.01), _at(700, z: -10)]),
        DetectionStatus.notDetected,
      );
    });

    test('a forward swing just below the threshold', () {
      expect(
        _statusOf([_at(0, z: 4), _at(700, z: -(forwardThreshold - 0.01))]),
        DetectionStatus.notDetected,
      );
    });

    test('a forward peak just after the window', () {
      expect(
        _statusOf([_at(0, z: 5), _at(swingWindow.inMilliseconds + 1, z: -10)]),
        DetectionStatus.notDetected,
      );
    });

    test('a forward swing weaker than the backswing', () {
      expect(
        _statusOf([_at(0, z: -10), _at(500, z: 5)]),
        DetectionStatus.notDetected,
      );
    });

    test('the same strength each way', () {
      expect(
        _statusOf([_at(0, z: 8), _at(700, z: -8)]),
        DetectionStatus.notDetected,
      );
    });

    test('a turn on another axis before the forward swing', () {
      expect(
        _statusOf([_at(0, y: -5), _at(500, z: 10)]),
        DetectionStatus.notDetected,
      );
    });
  });

  group('evaluateSwing wobble', () {
    test('is 0 for a swing that stays on its axis', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(100, z: -10),
      ]);

      expect(detection.wobble, 0);
    });

    test('adds up the turn off the axis during the forward swing', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(100, z: -10, x: 3),
        _at(200, z: -10, x: 3),
      ]);

      expect(detection.status, DetectionStatus.detected);
      expect(detection.wobble, closeTo(0.6, 1e-9));
    });

    test('ignores readings after the swing window', () {
      final detection = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(100, z: -10),
        _at(swingWindow.inMilliseconds + 100, z: -10, x: 3),
      ]);

      expect(detection.wobble, 0);
    });

    test('is 0 when no throw is detected', () {
      expect(ThrowDetection.evaluateSwing([_at(0, x: 4)]).wobble, 0);
    });
  });
}
