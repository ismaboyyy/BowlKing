import 'dart:math';

import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_outcome.dart';
import 'package:game/domain/entities/throw_result.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

const Duration _hapticsTimeout = Duration(milliseconds: 1_000);

class PlayThrow {
  PlayThrow(this._throwDetector, this._haptics, {Random? random})
    : _random = random ?? Random();

  final ThrowDetectorRepository _throwDetector;
  final HapticsRepository _haptics;
  final Random _random;

  /// Throws [MotionSensorUnavailableException] when a motion sensor is lost.
  Future<ThrowOutcome> call({
    required BallWeight weight,
    required List<PinSpot> standing,
    required bool bumpers,
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) async {
    final detection = await _throwDetector.detectThrow(
      onAim: onAim,
      onSpeed: onSpeed,
      confirmedAim: confirmedAim,
    );
    await _vibrate(detection.status);
    return (
      status: detection.status,
      result: detection.status == DetectionStatus.detected
          ? ThrowResult.simulateThrow(
              detection: detection,
              weight: weight,
              standing: standing,
              bumpers: bumpers,
              random: _random,
            )
          : null,
    );
  }

  Future<void> _vibrate(DetectionStatus status) async {
    try {
      await switch (status) {
        DetectionStatus.detected => _haptics.confirmThrow(),
        DetectionStatus.notDetected => _haptics.rejectThrow(),
        DetectionStatus.cancelled => Future<void>.value(),
      }.timeout(_hapticsTimeout);
    } on Exception {
      // A missing vibration must not stop the throw.
    }
  }
}
