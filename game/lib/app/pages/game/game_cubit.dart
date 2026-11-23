import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/pages/game/thrown_ball.dart';
import 'package:game/domain/entities/ball_call.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/game_result.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_result.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/play_throw.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit(
    GameSettings settings, {
    required this._playThrow,
    required this._throwDetector,
  }) : super(GameState(settings));

  final PlayThrow _playThrow;
  final ThrowDetectorRepository _throwDetector;
  int _attempt = 0;

  GameResult get result => GameResult(
    settings: state.settings,
    scorecard: state.scorecard,
    finalScore: state.scorecard.runningTotals.last!,
  );

  void playAgain() {
    if (state.view == GameView.finished) emit(GameState(state.settings));
  }

  void selectWeight(BallWeight weight) => emit(state.copyWith(weight: weight));

  Future<void> throwBall() async {
    final attempt = ++_attempt;
    emit(state.copyWith(view: GameView.swing, aimAngle: 0, aimReady: false));
    try {
      final outcome = await _playThrow(
        weight: state.weight,
        standing: state.standingPins,
        bumpers: state.settings.bumpers,
        onAim: (angle) {
          if (!isClosed &&
              _attempt == attempt &&
              state.view == GameView.swing) {
            emit(state.copyWith(aimAngle: angle, aimReady: true));
          }
        },
      );
      if (isClosed || _attempt != attempt || state.view != GameView.swing) {
        return;
      }
      switch (outcome) {
        case (status: DetectionStatus.detected, result: final result?):
          _addBall(result);
        case (status: DetectionStatus.notDetected, result: _):
          emit(state.copyWith(view: GameView.notDetected));
        case _:
          break;
      }
    } on MotionSensorUnavailableException catch (error) {
      if (!isClosed && _attempt == attempt) {
        emit(state.copyWith(lostSensors: error.missing));
      }
    }
  }

  void _addBall(ThrowResult result) {
    final before = state.scorecard;
    final frameIndex = before.currentFrame;
    final scorecard = before.addBall(result.knockedPins.length);
    final frame = scorecard.frames[scorecard.currentFrame];
    // A new frame, or a strike or spare in the last frame, sets up a full rack
    final standingPins = frame.standingPins == state.settings.pinCount
        ? PinLayout(state.settings.pinCount).spots
        : [
            for (final spot in state.standingPins)
              if (!result.knockedPins.contains(spot.number)) spot,
          ];
    emit(
      state.copyWith(
        scorecard: scorecard,
        standingPins: standingPins,
        thrownBall: ThrownBall(
          result: result,
          standingBefore: state.standingPins,
          frame: frameIndex + 1,
          ball: before.currentBall,
          call: BallCall.ofMark(scorecard.frames[frameIndex].marks.last),
        ),
        view: GameView.result,
      ),
    );
  }

  void nextThrow() {
    if (state.view != GameView.result) return;
    emit(
      state.copyWith(
        view: state.scorecard.isOver ? GameView.finished : GameView.throwSetup,
      ),
    );
  }

  Future<void> retryThrow() async {
    if (state.view == GameView.notDetected) await throwBall();
  }

  void cancelThrow() {
    if (state.view != GameView.swing) return;
    _attempt++;
    emit(state.copyWith(view: GameView.throwSetup));
    _throwDetector.cancelDetection();
  }
}
