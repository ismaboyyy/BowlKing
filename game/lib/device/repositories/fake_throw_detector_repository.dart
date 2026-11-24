import 'dart:async';

import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

/// About the time a player takes to swing.
const Duration fakeSwingTime = Duration(milliseconds: 1_000);

/// In rad/s, inside the range measured on real throws.
const double fakeSwingSpeed = 9;

/// Time between two speeds reported while the fake swing goes on.
const Duration fakeSpeedTick = Duration(milliseconds: 50);

/// Debug builds only, for simulators without motion sensors.
class FakeThrowDetectorRepository implements ThrowDetectorRepository {
  FakeThrowDetectorRepository({
    this.detects = true,
    this.swingTime = fakeSwingTime,
    this.speedTick = fakeSpeedTick,
    this.faked = const {MotionSensor.gyroscope, MotionSensor.accelerometer},
    this.sensors,
  });

  final bool detects;
  final Duration swingTime;
  final Duration speedTick;
  final Set<MotionSensor> faked;

  /// Checks the sensors that are not in [faked].
  final ThrowDetectorRepository? sensors;

  Completer<ThrowDetection>? _detection;
  Timer? _timer;
  Timer? _speedTimer;

  @override
  Future<Set<MotionSensor>> findMissingSensors() async {
    final missing = await sensors?.findMissingSensors() ?? {};
    return missing.difference(faked);
  }

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) {
    cancelDetection();
    final detection = Completer<ThrowDetection>();
    _detection = detection;
    onAim?.call(0);
    void start(double? angle) {
      if (_detection != detection) return;
      if (angle == null) {
        cancelDetection();
        return;
      }
      if (detects) {
        final swing = Stopwatch()..start();
        _speedTimer = Timer.periodic(speedTick, (_) {
          final progress =
              swing.elapsed.inMicroseconds / swingTime.inMicroseconds;
          onSpeed?.call(fakeSwingSpeed * progress.clamp(0.0, 1.0));
        });
      }
      _timer = Timer(swingTime, () {
        if (detects) onSpeed?.call(fakeSwingSpeed);
        _finish(
          detects
              ? ThrowDetection(
                  status: DetectionStatus.detected,
                  speed: fakeSwingSpeed,
                  aimAngle: angle,
                )
              : const ThrowDetection(status: DetectionStatus.notDetected),
        );
      });
    }

    if (confirmedAim == null) {
      start(0);
    } else {
      unawaited(confirmedAim.then(start));
    }
    return detection.future;
  }

  @override
  void cancelDetection() {
    _finish(const ThrowDetection(status: DetectionStatus.cancelled));
  }

  void _finish(ThrowDetection result) {
    _timer?.cancel();
    _timer = null;
    _speedTimer?.cancel();
    _speedTimer = null;
    final detection = _detection;
    _detection = null;
    if (detection != null && !detection.isCompleted) detection.complete(result);
  }
}
