import 'package:game/domain/entities/throw_detection.dart';

abstract interface class ThrowDetectorRepository {
  Future<bool> hasGyroscope();

  /// Throws [GyroscopeUnavailableException] on a stream error or when no
  /// reading arrives within the reading window.
  Future<ThrowDetection> detectThrow({void Function(double angle)? onAim});

  void cancelDetection();
}

class GyroscopeUnavailableException implements Exception {
  const GyroscopeUnavailableException();
}
