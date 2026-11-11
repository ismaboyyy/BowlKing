import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/ball_call.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_result.dart';

/// The ball the Result screen shows.
class ThrownBall extends Equatable {
  const ThrownBall({
    required this.result,
    required this.standingBefore,
    required this.frame,
    required this.ball,
    required this.call,
  });

  final ThrowResult result;
  final List<PinSpot> standingBefore;

  /// From 1, as shown to the player.
  final int frame;
  final int ball;

  final BallCall call;

  @override
  List<Object> get props => [result, standingBefore, frame, ball, call];
}
