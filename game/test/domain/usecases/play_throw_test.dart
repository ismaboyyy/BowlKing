import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/entities/throw_outcome.dart';
import 'package:game/domain/entities/throw_result.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/play_throw.dart';

class _FakeThrowDetectorRepository implements ThrowDetectorRepository {
  _FakeThrowDetectorRepository(this.detection);

  final Future<ThrowDetection> Function() detection;
  void Function(double speed)? speedChanged;

  @override
  Future<Set<MotionSensor>> findMissingSensors() async => {};

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) {
    speedChanged = onSpeed;
    return detection();
  }

  @override
  void cancelDetection() {}
}

class _FakeHapticsRepository implements HapticsRepository {
  _FakeHapticsRepository({this.fails = false});

  final bool fails;
  final List<String> buzzes = [];

  @override
  Future<void> tap() async {}

  @override
  Future<void> confirmThrow() async {
    if (fails) throw Exception('no vibrator');
    buzzes.add('confirm');
  }

  @override
  Future<void> rejectThrow() async {
    if (fails) throw Exception('no vibrator');
    buzzes.add('reject');
  }

  @override
  Future<void> hitPins() async {}
}

const ThrowDetection _detected = ThrowDetection(
  status: DetectionStatus.detected,
  speed: 9,
);

const int _seed = 3;

Future<ThrowOutcome> _play(
  ThrowDetection detection,
  HapticsRepository haptics,
) => PlayThrow(
  _FakeThrowDetectorRepository(() async => detection),
  haptics,
  random: Random(_seed),
)(weight: BallWeight.heavy, standing: PinLayout(10).spots, bumpers: true);

void main() {
  group('PlayThrow', () {
    test('buzzes once and picks the pins when the throw is detected', () async {
      final haptics = _FakeHapticsRepository();

      final outcome = await _play(_detected, haptics);

      expect(outcome.status, DetectionStatus.detected);
      expect(
        outcome.result,
        ThrowResult.simulateThrow(
          detection: _detected,
          weight: BallWeight.heavy,
          standing: PinLayout(10).spots,
          bumpers: true,
          random: Random(_seed),
        ),
      );
      expect(haptics.buzzes, ['confirm']);
    });

    test('passes the live speed from the detector on', () async {
      final detector = _FakeThrowDetectorRepository(() async => _detected);
      final speeds = <double>[];

      await PlayThrow(detector, _FakeHapticsRepository())(
        weight: BallWeight.heavy,
        standing: PinLayout(10).spots,
        bumpers: true,
        onSpeed: speeds.add,
      );
      detector.speedChanged?.call(4);

      expect(speeds, [4]);
    });

    test('buzzes twice when the throw is not detected', () async {
      final haptics = _FakeHapticsRepository();
      const notDetected = ThrowDetection(status: DetectionStatus.notDetected);

      final outcome = await _play(notDetected, haptics);

      expect(outcome.status, DetectionStatus.notDetected);
      expect(outcome.result, isNull);
      expect(haptics.buzzes, ['reject']);
    });

    test('does not buzz when the throw is cancelled', () async {
      final haptics = _FakeHapticsRepository();
      const cancelled = ThrowDetection(status: DetectionStatus.cancelled);

      final outcome = await _play(cancelled, haptics);

      expect(outcome.status, DetectionStatus.cancelled);
      expect(outcome.result, isNull);
      expect(haptics.buzzes, isEmpty);
    });

    test('goes on when the vibration fails', () async {
      final haptics = _FakeHapticsRepository(fails: true);

      expect((await _play(_detected, haptics)).result, isNotNull);
    });

    test('passes on a lost motion sensor', () {
      final playThrow = PlayThrow(
        _FakeThrowDetectorRepository(
          () async => throw const MotionSensorUnavailableException({
            MotionSensor.accelerometer,
          }),
        ),
        _FakeHapticsRepository(),
      );

      expect(
        playThrow(
          weight: BallWeight.medium,
          standing: PinLayout(10).spots,
          bumpers: true,
        ),
        throwsA(isA<MotionSensorUnavailableException>()),
      );
    });
  });
}
