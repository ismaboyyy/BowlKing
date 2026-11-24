import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/entities/throw_result.dart';

const ThrowDetection _clean = ThrowDetection(
  status: DetectionStatus.detected,
  speed: 8.5,
);

const ThrowDetection _soft = ThrowDetection(
  status: DetectionStatus.detected,
  speed: 4,
);

const ThrowDetection _wobbly = ThrowDetection(
  status: DetectionStatus.detected,
  speed: 8.5,
  wobble: 60 * pi / 180,
);

const int _throws = 500;

ThrowResult _throw(
  int seed, {
  ThrowDetection detection = _clean,
  BallWeight weight = BallWeight.medium,
  List<PinSpot>? standing,
  bool bumpers = true,
}) => ThrowResult.simulateThrow(
  detection: detection,
  weight: weight,
  standing: standing ?? PinLayout(10).spots,
  bumpers: bumpers,
  random: Random(seed),
);

void main() {
  group('simulateThrow', () {
    test('throw power follows peak speed and caps at full', () {
      expect(_throw(3, detection: _soft).power, lessThan(_throw(3).power));
      const strong = ThrowDetection(
        status: DetectionStatus.detected,
        speed: 20,
      );
      expect(_throw(3, detection: strong).power, 1);
    });

    test('the selected aim moves the ball toward the same side', () {
      for (final sign in [-1.0, 1.0]) {
        final result = _throw(
          3,
          detection: ThrowDetection(
            status: DetectionStatus.detected,
            speed: 8.5,
            aimAngle: sign * pi / 6,
          ),
        );
        expect((result.ballLine.end - 0.5) * sign, greaterThan(0.2));
      }
    });
    test('starts every ball in the middle of the lane', () {
      for (var seed = 0; seed < 20; seed++) {
        expect(_throw(seed).ballLine.start, 0.5);
      }
    });

    test('gives the same result for the same seed', () {
      expect(_throw(7), _throw(7));
    });

    test('a clean throw at a good speed always knocks the head pin', () {
      for (var seed = 0; seed < _throws; seed++) {
        expect(_throw(seed).knockedPins, contains(1));
      }
    });

    test('straight aim stays centered at every speed and weight', () {
      for (final detection in [_clean, _soft, _wobbly]) {
        for (final weight in BallWeight.values) {
          for (var seed = 0; seed < 10; seed++) {
            final result = _throw(
              seed,
              detection: detection,
              weight: weight,
              bumpers: false,
            );
            expect(result.ballLine.end, 0.5);
          }
        }
      }
    });

    test('an off-center aim stays on the same path across seeds', () {
      const detection = ThrowDetection(
        status: DetectionStatus.detected,
        speed: 8.5,
        aimAngle: pi / 12,
      );
      final line = _throw(0, detection: detection, bumpers: false).ballLine;
      expect(line.end, greaterThan(0.5));
      for (var seed = 1; seed < 10; seed++) {
        expect(_throw(seed, detection: detection).ballLine, line);
      }
    });

    test('a heavier ball can reach a pin farther from the same path', () {
      const detection = ThrowDetection(
        status: DetectionStatus.detected,
        speed: 8.5,
        aimAngle: pi / 20,
      );
      final standing = PinLayout(1).spots;
      expect(
        _throw(
          0,
          detection: detection,
          standing: standing,
          weight: BallWeight.light,
        ).knockedPins,
        isEmpty,
      );
      expect(
        _throw(
          0,
          detection: detection,
          standing: standing,
          weight: BallWeight.heavy,
        ).knockedPins,
        {1},
      );
    });

    test('extreme aim reaches the gutter or the bumper on the aimed side', () {
      for (final sign in [-1.0, 1.0]) {
        final detection = ThrowDetection(
          status: DetectionStatus.detected,
          speed: 8.5,
          aimAngle: sign * pi / 6,
        );
        final gutter = _throw(0, detection: detection, bumpers: false);
        expect(gutter.ballLine.end, sign < 0 ? 0 : 1);
        expect(gutter.knockedPins, isEmpty);
        final bumper = _throw(0, detection: detection);
        expect(bumper.ballLine.end, inExclusiveRange(0, 1));
        expect((bumper.ballLine.end - 0.5) * sign, greaterThan(0));
      }
    });

    test('only a ball that left the lane is in the gutter', () {
      const extreme = ThrowDetection(
        status: DetectionStatus.detected,
        speed: 8.5,
        aimAngle: pi / 6,
      );
      expect(_throw(0, detection: extreme, bumpers: false).isGutter, isTrue);
      expect(_throw(0, detection: extreme).isGutter, isFalse);
      expect(_throw(0).isGutter, isFalse);
    });

    test('a ball on the lane that knocks nothing is not a gutter', () {
      const extreme = ThrowDetection(
        status: DetectionStatus.detected,
        speed: 8.5,
        aimAngle: pi / 6,
      );
      final result = _throw(
        0,
        detection: extreme,
        standing: PinLayout(1).spots,
      );
      expect(result.knockedPins, isEmpty);
      expect(result.isGutter, isFalse);
    });

    test('only knocks pins that are standing', () {
      final standing = [
        for (final spot in PinLayout(10).spots)
          if (spot.number >= 7) spot,
      ];
      for (var seed = 0; seed < _throws; seed++) {
        final knocked = _throw(seed, standing: standing).knockedPins;
        expect(knocked.every((pin) => pin >= 7), isTrue);
      }
    });

    test('knocks the single pin of a 1 pin game with a clean throw', () {
      expect(_throw(3, standing: PinLayout(1).spots).knockedPins, {1});
    });
  });
}
