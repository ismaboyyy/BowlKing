import 'package:game/domain/entities/throw_detection.dart';

abstract class ThrowDetectorRepository {
  Future<bool> hasGyroscope();

  /// Throws [GyroscopeUnavailableException] on a stream error or when no
  /// reading arrives within the reading window.
  Future<ThrowDetection> detectThrow();

  void cancelDetection();
}

class GyroscopeUnavailableException implements Exception {
  const GyroscopeUnavailableException();
}
