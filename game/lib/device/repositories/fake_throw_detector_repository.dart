import 'dart:async';

import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

/// About the time a player takes to swing.
const Duration fakeSwingTime = Duration(milliseconds: 1_000);

/// In rad/s, inside the range measured on real throws.
const double fakeSwingSpeed = 9;

/// Debug builds only, for simulators without motion sensors.
class FakeThrowDetectorRepository implements ThrowDetectorRepository {
  FakeThrowDetectorRepository({
    this.detects = true,
    this.swingTime = fakeSwingTime,
    this.faked = const {MotionSensor.gyroscope, MotionSensor.accelerometer},
    this.sensors,
  });

  final bool detects;
  final Duration swingTime;
  final Set<MotionSensor> faked;

  /// Checks the sensors that are not in [faked].
  final ThrowDetectorRepository? sensors;

  Completer<ThrowDetection>? _detection;
  Timer? _timer;

  @override
  Future<Set<MotionSensor>> findMissingSensors() async {
    final missing = await sensors?.findMissingSensors() ?? {};
    return missing.difference(faked);
  }

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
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
      _timer = Timer(
        swingTime,
        () => _finish(
          detects
              ? ThrowDetection(
                  status: DetectionStatus.detected,
                  speed: fakeSwingSpeed,
                  aimAngle: angle,
                )
              : const ThrowDetection(status: DetectionStatus.notDetected),
        ),
      );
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
    final detection = _detection;
    _detection = null;
    if (detection != null && !detection.isCompleted) detection.complete(result);
  }
}
