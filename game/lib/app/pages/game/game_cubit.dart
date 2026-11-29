import 'dart:async';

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
  Completer<double?>? _aimConfirmation;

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
    if (state.view != GameView.throwSetup &&
        state.view != GameView.notDetected) {
      return;
    }
    final attempt = ++_attempt;
    final confirmation = Completer<double?>();
    _aimConfirmation = confirmation;
    final keepsAim = state.view == GameView.notDetected && state.aimConfirmed;
    if (keepsAim) confirmation.complete(state.aimAngle);
    emit(
      state.copyWith(
        view: GameView.swing,
        aimAngle: keepsAim ? state.aimAngle : 0,
        aimReady: keepsAim,
        aimConfirmed: keepsAim,
        power: 0,
      ),
    );
    try {
      final outcome = await _playThrow(
        weight: state.weight,
        standing: state.standingPins,
        bumpers: state.settings.bumpers,
        confirmedAim: confirmation.future,
        onAim: (angle) {
          if (!isClosed &&
              _attempt == attempt &&
              state.view == GameView.swing &&
              !state.aimConfirmed) {
            emit(state.copyWith(aimAngle: angle, aimReady: true));
          }
        },
        onSpeed: (speed) {
          if (!isClosed &&
              _attempt == attempt &&
              state.view == GameView.swing &&
              state.aimConfirmed) {
            emit(
              state.copyWith(power: ThrowResult.powerOf(speed, state.weight)),
            );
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
    } finally {
      if (!confirmation.isCompleted) confirmation.complete(null);
      if (_aimConfirmation == confirmation) _aimConfirmation = null;
    }
  }

  void confirmAim() {
    final confirmation = _aimConfirmation;
    if (state.view != GameView.swing ||
        !state.aimReady ||
        confirmation == null ||
        confirmation.isCompleted) {
      return;
    }
    confirmation.complete(state.aimAngle);
    emit(state.copyWith(aimConfirmed: true));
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
          call: BallCall.ofMark(
            scorecard.frames[frameIndex].marks.last,
            inGutter: result.isGutter,
          ),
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
    emit(state.copyWith(view: GameView.throwSetup, power: 0));
    _throwDetector.cancelDetection();
  }

  @override
  Future<void> close() {
    if (_aimConfirmation != null) _throwDetector.cancelDetection();
    return super.close();
  }
}
