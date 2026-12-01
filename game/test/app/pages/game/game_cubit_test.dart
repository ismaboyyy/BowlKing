import 'dart:async';
import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/domain/entities/ball_call.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/scorecard.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/play_throw.dart';

const double _goodSpeed = 8.5;

/// A seed whose first ball on 10 pins leaves some pins standing.
const int _openFrameSeed = 1;

Matcher _showing(GameView view) =>
    isA<GameState>().having((state) => state.view, 'view', view);

class _FakeThrowDetectorRepository implements ThrowDetectorRepository {
  Completer<ThrowDetection> _detection = Completer();
  bool cancelled = false;
  void Function(double angle)? aimChanged;
  void Function(double speed)? speedChanged;
  Future<double?>? confirmation;

  /// A detected throw is at a good speed, straight unless [aimAngle] says so.
  void finish(DetectionStatus status, {double aimAngle = 0}) =>
      _detection.complete(
        ThrowDetection(
          status: status,
          speed: status == DetectionStatus.detected ? _goodSpeed : 0,
          aimAngle: aimAngle,
        ),
      );

  void fail() => _detection.completeError(
    const MotionSensorUnavailableException({MotionSensor.accelerometer}),
  );

  @override
  Future<Set<MotionSensor>> findMissingSensors() async => {};

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) {
    aimChanged = onAim;
    speedChanged = onSpeed;
    confirmation = confirmedAim;
    _detection = Completer();
    return _detection.future;
  }

  @override
  void cancelDetection() {
    cancelled = true;
    if (!_detection.isCompleted) finish(DetectionStatus.cancelled);
  }
}

class _FakeHapticsRepository implements HapticsRepository {
  @override
  Future<void> tap() async {}

  @override
  Future<void> confirmThrow() async {}

  @override
  Future<void> rejectThrow() async {}

  @override
  Future<void> hitPins() async {}
}

void main() {
  final settings = GameSettings(pinCount: 7, frameCount: 2, bumpers: false);
  late _FakeThrowDetectorRepository throwDetector;

  setUp(() => throwDetector = _FakeThrowDetectorRepository());

  GameCubit buildCubit() => GameCubit(
    settings,
    playThrow: PlayThrow(throwDetector, _FakeHapticsRepository()),
    throwDetector: throwDetector,
  );

  final swing = GameState(settings, view: GameView.swing);

  test('starts on Throw setup with the settings and a medium ball', () {
    final state = buildCubit().state;
    expect(state.settings, settings);
    expect(state.scorecard, Scorecard(settings));
    expect(state.weight, BallWeight.medium);
    expect(state.view, GameView.throwSetup);
    expect(state.lostSensors, isEmpty);
  });

  test('confirms the current aim once calibration is ready', () async {
    final cubit = buildCubit();
    final attempt = cubit.throwBall();
    cubit.confirmAim();
    expect(cubit.state.aimConfirmed, isFalse);
    throwDetector.aimChanged?.call(0.2);
    cubit.confirmAim();
    throwDetector.aimChanged?.call(-0.3);
    expect(cubit.state.aimConfirmed, isTrue);
    expect(cubit.state.aimAngle, 0.2);
    expect(await throwDetector.confirmation, 0.2);
    cubit.cancelThrow();
    await attempt;
    await cubit.close();
  });

  test(
    'live aim is reset for each attempt and ignored after cancellation',
    () async {
      final cubit = buildCubit();
      final first = cubit.throwBall();
      final previousAim = throwDetector.aimChanged;
      throwDetector.aimChanged?.call(0.2);
      expect(cubit.state.aimReady, isTrue);
      expect(cubit.state.aimAngle, 0.2);
      cubit.cancelThrow();
      await first;
      throwDetector.aimChanged?.call(-0.3);
      expect(cubit.state.aimAngle, 0.2);
      final second = cubit.throwBall();
      previousAim?.call(0.4);
      expect(cubit.state.aimReady, isFalse);
      expect(cubit.state.aimAngle, 0);
      cubit.cancelThrow();
      await second;
      await cubit.close();
    },
  );

  test('power follows the swing speed once the aim is locked', () async {
    final cubit = buildCubit();
    final attempt = cubit.throwBall();
    throwDetector.aimChanged?.call(0.2);
    throwDetector.speedChanged?.call(4.5);
    expect(cubit.state.power, 0);

    cubit.confirmAim();
    throwDetector.speedChanged?.call(4.5);
    expect(cubit.state.power, 0.5);
    throwDetector.speedChanged?.call(50);
    expect(cubit.state.power, 1);
    cubit.cancelThrow();
    await attempt;
    await cubit.close();
  });

  test('power is measured against the selected ball', () async {
    final cubit = buildCubit()..selectWeight(BallWeight.heavy);
    final attempt = cubit.throwBall();
    throwDetector.aimChanged?.call(0.2);
    cubit.confirmAim();

    // A heavy ball reaches full power at twice the speed of 6 rad/s
    throwDetector.speedChanged?.call(6);
    expect(cubit.state.power, 0.5);
    cubit.cancelThrow();
    await attempt;
    await cubit.close();
  });

  test('power starts empty for each throw and after a cancel', () async {
    final cubit = buildCubit();
    final first = cubit.throwBall();
    throwDetector.aimChanged?.call(0.2);
    cubit.confirmAim();
    throwDetector.speedChanged?.call(4.5);
    final previousSpeed = throwDetector.speedChanged;
    cubit.cancelThrow();
    await first;
    expect(cubit.state.power, 0);

    final second = cubit.throwBall();
    previousSpeed?.call(9);
    expect(cubit.state.power, 0);
    cubit.cancelThrow();
    await second;
    await cubit.close();
  });

  blocTest<GameCubit, GameState>(
    'selects a ball weight',
    build: buildCubit,
    act: (cubit) => cubit.selectWeight(BallWeight.heavy),
    expect: () => [GameState(settings, weight: BallWeight.heavy)],
  );

  blocTest<GameCubit, GameState>(
    'throws with the selected weight',
    build: buildCubit,
    act: (cubit) => cubit
      ..selectWeight(BallWeight.light)
      ..throwBall(),
    expect: () => [
      GameState(settings, weight: BallWeight.light),
      GameState(settings, weight: BallWeight.light, view: GameView.swing),
    ],
  );

  blocTest<GameCubit, GameState>(
    'shows the result when the throw is detected',
    build: buildCubit,
    act: (cubit) async {
      unawaited(cubit.throwBall());
      throwDetector.finish(DetectionStatus.detected);
    },
    expect: () => [swing, _showing(GameView.result)],
  );

  blocTest<GameCubit, GameState>(
    'shows not detected when no throw comes',
    build: buildCubit,
    act: (cubit) async {
      unawaited(cubit.throwBall());
      throwDetector.finish(DetectionStatus.notDetected);
    },
    expect: () => [swing, GameState(settings, view: GameView.notDetected)],
  );

  blocTest<GameCubit, GameState>(
    'goes back to Throw setup on cancel and counts nothing',
    build: buildCubit,
    act: (cubit) async {
      unawaited(cubit.throwBall());
      cubit.cancelThrow();
    },
    expect: () => [swing, GameState(settings)],
    verify: (_) => expect(throwDetector.cancelled, isTrue),
  );

  blocTest<GameCubit, GameState>(
    'retries a missed throw until it is detected',
    build: buildCubit,
    act: (cubit) async {
      unawaited(cubit.throwBall());
      throwDetector.finish(DetectionStatus.notDetected);
      await Future<void>.delayed(Duration.zero);
      unawaited(cubit.retryThrow());
      throwDetector.finish(DetectionStatus.detected);
    },
    expect: () => [
      swing,
      GameState(settings, view: GameView.notDetected),
      swing,
      _showing(GameView.result),
    ],
  );

  test('a retry aims again like a new throw', () async {
    final cubit = buildCubit();
    final missed = cubit.throwBall();
    throwDetector.aimChanged?.call(0.2);
    cubit.confirmAim();
    throwDetector.finish(DetectionStatus.notDetected);
    await missed;

    final retry = cubit.retryThrow();
    expect(cubit.state.view, GameView.swing);
    expect(cubit.state.aimReady, isFalse);
    expect(cubit.state.aimConfirmed, isFalse);
    expect(cubit.state.aimAngle, 0);

    throwDetector.aimChanged?.call(-0.4);
    expect(cubit.state.aimReady, isTrue);
    expect(cubit.state.aimAngle, -0.4);

    cubit.confirmAim();
    expect(await throwDetector.confirmation, -0.4);
    cubit.cancelThrow();
    await retry;
    await cubit.close();
  });

  blocTest<GameCubit, GameState>(
    'retries only after a missed throw',
    build: buildCubit,
    act: (cubit) => cubit.retryThrow(),
    expect: () => <GameState>[],
  );

  blocTest<GameCubit, GameState>(
    'reports the lost motion sensor',
    build: buildCubit,
    act: (cubit) async {
      unawaited(cubit.throwBall());
      throwDetector.fail();
    },
    expect: () => [
      swing,
      swing.copyWith(lostSensors: {MotionSensor.accelerometer}),
    ],
  );

  group('with 1 pin, where a clean throw always hits', () {
    GameCubit buildOnePinCubit(int frameCount) => GameCubit(
      GameSettings(pinCount: 1, frameCount: frameCount),
      playThrow: PlayThrow(throwDetector, _FakeHapticsRepository()),
      throwDetector: throwDetector,
    );

    Future<void> throwStrike(GameCubit cubit) async {
      unawaited(cubit.throwBall());
      throwDetector.finish(DetectionStatus.detected);
      await Future<void>.delayed(Duration.zero);
    }

    test('a detected throw adds the ball and shows what was thrown', () async {
      final cubit = buildOnePinCubit(2);
      await throwStrike(cubit);

      final state = cubit.state;
      expect(state.view, GameView.result);
      expect(state.scorecard.frames.first.balls, [1]);
      expect(state.thrownBall!.frame, 1);
      expect(state.thrownBall!.ball, 1);
      expect(state.thrownBall!.call, BallCall.strike);
      expect(state.thrownBall!.standingBefore, PinLayout(1).spots);
      expect(state.thrownBall!.result.knockedPins, {1});
      expect(state.nextStep, NextStep.nextFrame);
      await cubit.close();
    });

    test('a ball past the lane edge with bumpers off is a gutter', () async {
      final cubit = GameCubit(
        GameSettings(pinCount: 1, frameCount: 2, bumpers: false),
        playThrow: PlayThrow(throwDetector, _FakeHapticsRepository()),
        throwDetector: throwDetector,
      );
      unawaited(cubit.throwBall());
      throwDetector.finish(DetectionStatus.detected, aimAngle: pi / 6);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.thrownBall!.call, BallCall.gutter);
      await cubit.close();
    });

    test(
      'a ball that stays on the lane and knocks nothing is a miss',
      () async {
        final cubit = buildOnePinCubit(2);
        unawaited(cubit.throwBall());
        throwDetector.finish(DetectionStatus.detected, aimAngle: pi / 6);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.thrownBall!.result.knockedPins, isEmpty);
        expect(cubit.state.thrownBall!.call, BallCall.miss);
        await cubit.close();
      },
    );

    test('next sets up a full rack for the next frame', () async {
      final cubit = buildOnePinCubit(2);
      await throwStrike(cubit);
      cubit.nextThrow();

      expect(cubit.state.view, GameView.throwSetup);
      expect(cubit.state.standingPins, PinLayout(1).spots);
      expect(cubit.state.scorecard.currentFrame, 1);
      await cubit.close();
    });

    test('the last frame gives bonus balls, then the final score', () async {
      final cubit = buildOnePinCubit(1);
      await throwStrike(cubit);
      expect(cubit.state.nextStep, NextStep.nextBall);
      cubit.nextThrow();
      expect(cubit.state.standingPins, PinLayout(1).spots);
      await throwStrike(cubit);
      expect(cubit.state.nextStep, NextStep.nextBall);
      cubit.nextThrow();
      await throwStrike(cubit);
      expect(cubit.state.nextStep, NextStep.finalScore);

      cubit.nextThrow();

      expect(cubit.state.view, GameView.finished);
      expect(cubit.state.scorecard.runningTotals.last, 3);
      expect(cubit.result.finalScore, 3);
      expect(cubit.result.settings, cubit.state.settings);
      expect(cubit.result.scorecard, cubit.state.scorecard);

      final settings = cubit.state.settings;
      cubit.playAgain();
      expect(cubit.state, GameState(settings));
      await cubit.close();
    });

    test('next does nothing outside Result', () {
      final cubit = buildOnePinCubit(1)..nextThrow();
      expect(cubit.state.view, GameView.throwSetup);
    });

    test('play again does not reset a game in progress', () async {
      final cubit = buildOnePinCubit(2);
      await throwStrike(cubit);
      final before = cubit.state;
      cubit.playAgain();
      expect(cubit.state, before);
      await cubit.close();
    });
  });

  test('a second ball shows Next frame and sets up a full rack', () async {
    final cubit = GameCubit(
      GameSettings(pinCount: 10, frameCount: 2),
      playThrow: PlayThrow(
        throwDetector,
        _FakeHapticsRepository(),
        random: Random(_openFrameSeed),
      ),
      throwDetector: throwDetector,
    );
    unawaited(cubit.throwBall());
    throwDetector.finish(DetectionStatus.detected);
    await Future<void>.delayed(Duration.zero);
    final afterFirst = cubit.state;
    final knocked = afterFirst.thrownBall!.result.knockedPins;
    expect(knocked.length, lessThan(10));
    expect(afterFirst.nextStep, NextStep.nextBall);
    expect(afterFirst.standingPins, hasLength(10 - knocked.length));
    expect(
      afterFirst.standingPins.map((spot) => spot.number),
      isNot(anyElement(isIn(knocked))),
    );

    cubit.nextThrow();
    unawaited(cubit.throwBall());
    throwDetector.finish(DetectionStatus.detected);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.thrownBall!.standingBefore, afterFirst.standingPins);
    expect(cubit.state.thrownBall!.ball, 2);
    expect(cubit.state.nextStep, NextStep.nextFrame);
    cubit.nextThrow();
    expect(cubit.state.standingPins, PinLayout(10).spots);
    await cubit.close();
  });
}
