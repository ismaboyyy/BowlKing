import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';

abstract interface class ThrowDetectorRepository {
  Future<Set<MotionSensor>> findMissingSensors();

  /// Throws [MotionSensorUnavailableException] on a stream error, when no
  /// reading arrives within the reading window, or when calibration fails.
  /// A null confirmation value cancels the attempt. [onSpeed] gets the peak
  /// swing speed so far, in rad/s, once the aim is confirmed.
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  });

  void cancelDetection();
}

class MotionSensorUnavailableException implements Exception {
  const MotionSensorUnavailableException(this.missing);

  final Set<MotionSensor> missing;
}
