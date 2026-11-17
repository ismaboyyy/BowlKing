import 'dart:collection';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/entities/throw_aim.dart';

/// Across the lane, each from 0 (left edge) to 1 (right edge).
typedef BallLine = ({double start, double end});

/// In rad/s.
const double _goodSpeedMin = 7;
const double _goodSpeedMax = 10;

/// In rad/s outside the good range, where the speed penalty is full.
const double _speedSlack = 3;

const double _cleanWobble = 20 * pi / 180;
const double _wobblyWobble = 45 * pi / 180;

/// Fractions of the lane width the ball can drift from the middle.
const double _bestSpread = 1 / 8;
const double _worstSpread = 1 / 2;

/// From the middle, where the ball's edge meets the lane edge.
const double _laneEdge = 0.39;

const Map<BallWeight, double> _drift = {
  BallWeight.light: 1.2,
  BallWeight.medium: 1,
  BallWeight.heavy: 0.8,
};

/// In pin spacings, how far from a pin's spot the ball still knocks it.
const Map<BallWeight, double> _reach = {
  BallWeight.light: 0.5,
  BallWeight.medium: 0.6,
  BallWeight.heavy: 0.7,
};

const Map<BallWeight, double> _chainChance = {
  BallWeight.light: 0.4,
  BallWeight.medium: 0.55,
  BallWeight.heavy: 0.7,
};

/// In pin spacings, the pins diagonally behind a pin.
const double _behind = 0.5;

class ThrowResult extends Equatable {
  const ThrowResult({required this.ballLine, required this.knockedPins});

  final BallLine ballLine;

  /// Pin numbers.
  final Set<int> knockedPins;

  /// The measured aim sets the path, with skill-dependent scatter around it.
  static ThrowResult simulateThrow({
    required ThrowDetection detection,
    required BallWeight weight,
    required List<PinSpot> standing,
    required bool bumpers,
    required Random random,
  }) {
    final spread =
        _bestSpread + (_worstSpread - _bestSpread) * _penaltyOf(detection);
    final side = random.nextBool() ? 1 : -1;
    final aim =
        detection.aimAngle.clamp(-maxAimAngle, maxAimAngle) /
        maxAimAngle *
        _laneEdge;
    var drift = aim + side * spread * _drift[weight]! * random.nextDouble();
    if (drift.abs() > _laneEdge) {
      if (!bumpers) {
        return ThrowResult(
          ballLine: (start: 0.5, end: drift > 0 ? 1 : 0),
          knockedPins: const {},
        );
      }
      drift = side * _laneEdge;
    }
    return ThrowResult(
      ballLine: (start: 0.5, end: 0.5 + drift),
      knockedPins: _knock(
        standing,
        drift * laneWidthInPinSpacings,
        weight,
        random,
      ),
    );
  }

  static double _penaltyOf(ThrowDetection detection) {
    final speed = detection.speed;
    final offSpeed = speed < _goodSpeedMin
        ? _goodSpeedMin - speed
        : max(0, speed - _goodSpeedMax);
    final speedPenalty = min(offSpeed / _speedSlack, 1.0);
    final wobblePenalty =
        ((detection.wobble - _cleanWobble) / (_wobblyWobble - _cleanWobble))
            .clamp(0.0, 1.0);
    return max(speedPenalty, wobblePenalty);
  }

  static Set<int> _knock(
    List<PinSpot> standing,
    double ballX,
    BallWeight weight,
    Random random,
  ) {
    final hit = [
      for (final spot in standing)
        if ((spot.x - ballX).abs() <= _reach[weight]!) spot,
    ];
    final knocked = {for (final spot in hit) spot.number};
    final falling = Queue.of(hit);
    while (falling.isNotEmpty) {
      final pin = falling.removeFirst();
      for (final spot in standing) {
        final isBehind =
            spot.row == pin.row + 1 && (spot.x - pin.x).abs() <= _behind;
        if (!isBehind || knocked.contains(spot.number)) continue;
        if (random.nextDouble() < _chainChance[weight]!) {
          knocked.add(spot.number);
          falling.add(spot);
        }
      }
    }
    return knocked;
  }

  @override
  List<Object> get props => [ballLine, knockedPins];
}
