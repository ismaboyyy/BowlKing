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

/// Average distance of the ball from the middle over many seeded throws.
double _averageDrift(ThrowDetection detection, {BallWeight? weight}) {
  var total = 0.0;
  for (var seed = 0; seed < _throws; seed++) {
    final line = _throw(
      seed,
      detection: detection,
      weight: weight ?? BallWeight.medium,
    ).ballLine;
    total += (line.end - line.start).abs();
  }
  return total / _throws;
}

void main() {
  group('simulateThrow', () {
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

    test('drifts more with a bad speed or a wobbly swing', () {
      final clean = _averageDrift(_clean);
      expect(_averageDrift(_soft), greaterThan(clean * 2));
      expect(_averageDrift(_wobbly), greaterThan(clean * 2));
    });

    test('a heavier ball drifts less', () {
      expect(
        _averageDrift(_wobbly, weight: BallWeight.heavy),
        lessThan(_averageDrift(_wobbly, weight: BallWeight.light)),
      );
    });

    test('a heavier ball knocks more pins on average', () {
      int pinsDown(BallWeight weight) => [
        for (var seed = 0; seed < _throws; seed++)
          _throw(seed, weight: weight).knockedPins.length,
      ].reduce((a, b) => a + b);

      expect(
        pinsDown(BallWeight.heavy),
        greaterThan(pinsDown(BallWeight.light)),
      );
    });

    test('with bumpers, the ball never ends in a gutter', () {
      for (var seed = 0; seed < _throws; seed++) {
        final line = _throw(seed, detection: _wobbly).ballLine;
        expect(line.end, inExclusiveRange(0, 1));
      }
    });

    test('without bumpers, a ball past the lane edge knocks nothing', () {
      var gutters = 0;
      for (var seed = 0; seed < _throws; seed++) {
        final result = _throw(seed, detection: _wobbly, bumpers: false);
        final end = result.ballLine.end;
        if (end <= 0 || end >= 1) {
          gutters++;
          expect(result.knockedPins, isEmpty);
        }
      }
      expect(gutters, greaterThan(0));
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
