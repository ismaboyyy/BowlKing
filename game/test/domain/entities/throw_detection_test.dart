import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/throw_detection.dart';

final DateTime _start = DateTime(2026, 10, 29);

GyroscopeReading _at(
  int ms, {
  double x = 0,
  double y = 0,
  double z = 0,
  double side = 0,
}) => GyroscopeReading(
  x: x,
  y: y,
  z: z,
  side: side,
  timestamp: _start.add(Duration(milliseconds: ms)),
);

DetectionStatus _statusOf(List<GyroscopeReading> readings) =>
    ThrowDetection.evaluateSwing(readings).status;

const DetectionStatus detected = DetectionStatus.detected;

void main() {
  test('measures the captured angles in either rotation direction', () {
    for (final sign in [-1.0, 1.0]) {
      final readings = [
        _at(0, z: sign * 4),
        _at(100, z: sign * 4),
        _at(200, z: -sign * 6),
        _at(300, z: -sign * 10),
        _at(350, z: -sign * 6, x: 20),
        _at(450, z: -sign * 2),
        _at(500, z: -sign * 20),
      ];
      final angles = ThrowDetection.measureFollowThrough(readings)!;
      expect(angles.backswingDegrees, closeTo(0.4 * 180 / pi, 1e-9));
      expect(angles.followThroughDegrees, closeTo(0.8 * 180 / pi, 1e-9));
      expect(ThrowDetection.evaluateSwing(readings).speed, 10);
    }
    expect(ThrowDetection.measureFollowThrough([_at(0, z: 6)]), isNull);
  });

  group('a backwards swing', () {
    // [lean] is the share of the forward turn around the side axis, negative
    // when the arm goes backwards
    List<GyroscopeReading> swing(double lean) => [
      _at(0, z: 5),
      _at(600, z: -6, side: lean * 6),
      _at(620, z: -10, side: lean * 10),
      _at(640, z: -8, side: lean * 8),
      _at(720, z: -7, side: lean * 7),
    ];

    test('is not a throw and does not move the speed', () {
      expect(_statusOf(swing(-1)), DetectionStatus.notDetected);
      expect(_statusOf(swing(-0.6)), DetectionStatus.notDetected);
      expect(ThrowDetection.liveSpeed(swing(-1)), 0);
    });

    test('is the only direction rejected', () {
      for (final lean in [1.0, 0.0, -0.4]) {
        expect(_statusOf(swing(lean)), detected, reason: 'lean $lean');
      }
    });

    test('is judged on the forward swing only, not on what follows it', () {
      final result = ThrowDetection.evaluateSwing([
        _at(0, z: 5),
        _at(1_150, z: -10),
        _at(1_190, z: -8),
        // Past the swing window, turning backwards
        _at(1_210, z: -40, side: -40),
      ]);
      expect(result.status, detected);
      expect(result.speed, 10);
    });

    test('leaves the next throw to count', () {
      final result = ThrowDetection.evaluateSwing([
        ...swing(-1),
        _at(2_000, z: 5),
        _at(2_600, z: -12, side: 12),
      ]);
      expect(result.status, detected);
      expect(result.speed, 12);
    });
  });

  group('evaluateSwing while collecting', () {
    ThrowDetection evaluate(List<GyroscopeReading> forward) =>
        ThrowDetection.evaluateSwing([
          _at(0, z: 5),
          ...forward,
        ], isComplete: false);

    test('keeps collecting while speed is rising', () {
      expect(
        evaluate([_at(600, z: -6), _at(620, z: -10)]).status,
        DetectionStatus.notDetected,
      );
    });

    test('a brief dip does not finish the gesture', () {
      expect(
        evaluate([
          _at(600, z: -6),
          _at(620, z: -10),
          _at(640, z: -8),
          _at(680, z: -9.5),
          _at(720, z: -8),
        ]).status,
        DetectionStatus.notDetected,
      );
    });

    test('a confirmed drop captures the peak and excludes later movement', () {
      final result = evaluate([
        _at(600, z: -6),
        _at(620, z: -10, x: 3).withAim(0.2),
        _at(640, z: -8, x: 3).withAim(-0.1),
        _at(720, z: -7, x: 3).withAim(-0.3),
        _at(740, z: -20, x: 50),
      ]);
      expect(result.status, DetectionStatus.detected);
      expect(result.speed, 10);
      expect(result.aimAngle, 0.2);
    });

    test('a sustained speed is bounded by the capture window', () {
      final result = evaluate([
        _at(600, z: -6),
        _at(600 + peakCaptureWindow.inMilliseconds, z: -6),
      ]);
      expect(result.status, DetectionStatus.detected);
      expect(result.speed, 6);
    });

    test('measurement ends at the swing window', () {
      final result = evaluate([
        _at(swingWindow.inMilliseconds - 40, z: -6),
        _at(swingWindow.inMilliseconds + 20, z: -10),
      ]);
      expect(result.status, DetectionStatus.detected);
      expect(result.speed, 6);
    });
  });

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

  group('liveSpeed', () {
    test('is 0 during the backswing', () {
      expect(ThrowDetection.liveSpeed([_at(0, z: 5), _at(100, z: 5)]), 0);
    });

    test('stays 0 until the forward swing is a throw, then holds the peak', () {
      final readings = [_at(0, z: 5), _at(600, z: -2)];
      expect(ThrowDetection.liveSpeed(readings), 0);

      readings.add(_at(620, z: -6));
      expect(ThrowDetection.liveSpeed(readings), 6);

      readings.add(_at(640, z: -4));
      expect(ThrowDetection.liveSpeed(readings), 6);
    });

    test('stays 0 for a forward swing below the threshold', () {
      final readings = [_at(0, z: 5), _at(600, z: -(forwardThreshold - 1))];

      expect(ThrowDetection.liveSpeed(readings), 0);
      expect(ThrowDetection.evaluateSwing(readings).status, isNot(detected));
    });

    test('stays 0 for a forward swing weaker than the backswing', () {
      final readings = [_at(0, z: 8), _at(600, z: -6.5)];

      expect(ThrowDetection.liveSpeed(readings), 0);
      expect(ThrowDetection.evaluateSwing(readings).status, isNot(detected));
    });

    test('stays 0 for a weak forward swing and its rebound', () {
      final readings = [_at(0, z: 5), _at(600, z: -4), _at(640, z: 4)];

      expect(ThrowDetection.liveSpeed(readings), 0);
      expect(ThrowDetection.evaluateSwing(readings).status, isNot(detected));
    });

    test('only moves for what evaluateSwing detects', () {
      final recordings = [
        [_at(0, z: 5), _at(700, z: -10)],
        [_at(0, z: 5), _at(600, z: -4)],
        [_at(0, z: 8), _at(600, z: -6.5)],
        [_at(0, z: 5), _at(600, z: -4), _at(640, z: 4)],
        [_at(0, z: 5), _at(600, z: -6), _at(620, z: -9), _at(640, z: -7)],
        [_at(0, z: 5), _at(swingWindow.inMilliseconds + 1, z: -10)],
        [_at(0, x: 6), _at(2000, z: 5), _at(2700, z: -10)],
      ];

      for (final readings in recordings) {
        final detection = ThrowDetection.evaluateSwing(readings);
        expect(
          ThrowDetection.liveSpeed(readings),
          detection.status == DetectionStatus.detected ? detection.speed : 0,
        );
      }
    });

    test('ignores a turn that has no backswing', () {
      expect(ThrowDetection.liveSpeed([_at(0, z: 2), _at(600, z: -4)]), 0);
    });

    test('is 0 with no readings', () {
      expect(ThrowDetection.liveSpeed([]), 0);
    });

    test('ends on the speed of the detected throw', () {
      final readings = [
        _at(0, z: 5),
        _at(600, z: -6),
        _at(620, z: -10),
        _at(640, z: -8),
        _at(720, z: -7),
      ];
      expect(
        ThrowDetection.liveSpeed(readings),
        ThrowDetection.evaluateSwing(readings).speed,
      );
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
}
