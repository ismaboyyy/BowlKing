import 'package:equatable/equatable.dart';
import 'package:game/app/pages/game/thrown_ball.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/scorecard.dart';

enum GameView { throwSetup, swing, result, notDetected, finished }

/// What the Result button leads to.
enum NextStep { nextBall, nextFrame, finalScore }

class GameState extends Equatable {
  GameState(
    this.settings, {
    Scorecard? scorecard,
    List<PinSpot>? standingPins,
    this.thrownBall,
    this.weight = BallWeight.medium,
    this.view = GameView.throwSetup,
    this.lostSensors = const {},
    this.aimAngle = 0,
    this.aimReady = false,
    this.aimConfirmed = false,
    this.power = 0,
  }) : scorecard = scorecard ?? Scorecard(settings),
       standingPins = standingPins ?? PinLayout(settings.pinCount).spots;

  final GameSettings settings;
  final Scorecard scorecard;

  /// The pins the next ball is thrown at.
  final List<PinSpot> standingPins;

  /// Null until the first ball is thrown.
  final ThrownBall? thrownBall;

  final BallWeight weight;
  final GameView view;
  final Set<MotionSensor> lostSensors;
  final double aimAngle;
  final bool aimReady;
  final bool aimConfirmed;

  /// The peak swing speed so far against the ball's full power, from 0 to 1.
  final double power;

  NextStep get nextStep {
    if (scorecard.isOver) return NextStep.finalScore;
    return scorecard.currentFrame + 1 == thrownBall?.frame
        ? NextStep.nextBall
        : NextStep.nextFrame;
  }

  GameState copyWith({
    Scorecard? scorecard,
    List<PinSpot>? standingPins,
    ThrownBall? thrownBall,
    BallWeight? weight,
    GameView? view,
    Set<MotionSensor>? lostSensors,
    double? aimAngle,
    bool? aimReady,
    bool? aimConfirmed,
    double? power,
  }) => GameState(
    settings,
    scorecard: scorecard ?? this.scorecard,
    standingPins: standingPins ?? this.standingPins,
    thrownBall: thrownBall ?? this.thrownBall,
    weight: weight ?? this.weight,
    view: view ?? this.view,
    lostSensors: lostSensors ?? this.lostSensors,
    aimAngle: aimAngle ?? this.aimAngle,
    aimReady: aimReady ?? this.aimReady,
    aimConfirmed: aimConfirmed ?? this.aimConfirmed,
    power: power ?? this.power,
  );

  @override
  List<Object?> get props => [
    settings,
    scorecard,
    standingPins,
    thrownBall,
    weight,
    view,
    lostSensors,
    aimAngle,
    aimReady,
    aimConfirmed,
    power,
  ];
}
