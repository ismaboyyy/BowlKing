import 'dart:collection';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/entities/throw_aim.dart';

/// Across the lane, each from 0 (left edge) to 1 (right edge).
typedef BallLine = ({double start, double end});

/// In rad/s, so a heavier ball needs a harder swing.
const Map<BallWeight, double> _fullPowerSpeed = {
  BallWeight.light: 6,
  BallWeight.medium: 9,
  BallWeight.heavy: 12,
};

const double _laneCenter = 0.5;

/// From the middle, where the ball's edge meets the lane edge.
const double _laneEdge = 0.39;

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
  const ThrowResult({
    required this.ballLine,
    required this.knockedPins,
    this.power = 0,
  });

  final BallLine ballLine;
  final double power;

  /// Pin numbers.
  final Set<int> knockedPins;

  /// Only a ball past the lane edge, with the bumpers off, reaches an edge.
  bool get isGutter => ballLine.end <= 0 || ballLine.end >= 1;

  /// From 0 to 1, [speed] in rad/s against the full-power speed of [weight].
  static double powerOf(double speed, BallWeight weight) =>
      (speed / _fullPowerSpeed[weight]!).clamp(0.0, 1.0);

  static ThrowResult simulateThrow({
    required ThrowDetection detection,
    required BallWeight weight,
    required List<PinSpot> standing,
    required bool bumpers,
    required Random random,
  }) {
    final aim =
        detection.aimAngle.clamp(-maxAimAngle, maxAimAngle) /
        maxAimAngle *
        _laneCenter;
    final power = powerOf(detection.speed, weight);
    if (aim.abs() > _laneEdge && !bumpers) {
      return ThrowResult(
        ballLine: (start: _laneCenter, end: aim > 0 ? 1 : 0),
        knockedPins: const {},
        power: power,
      );
    }
    final offset = aim.clamp(-_laneEdge, _laneEdge);
    return ThrowResult(
      ballLine: (start: _laneCenter, end: _laneCenter + offset),
      power: power,
      knockedPins: _knock(
        standing,
        offset * laneWidthInPinSpacings,
        weight,
        power,
        random,
      ),
    );
  }

  static Set<int> _knock(
    List<PinSpot> standing,
    double ballX,
    BallWeight weight,
    double power,
    Random random,
  ) {
    final chainChance = _chainChance[weight]! * power;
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
        if (random.nextDouble() < chainChance) {
          knocked.add(spot.number);
          falling.add(spot);
        }
      }
    }
    return knocked;
  }

  @override
  List<Object> get props => [ballLine, knockedPins, power];
}
