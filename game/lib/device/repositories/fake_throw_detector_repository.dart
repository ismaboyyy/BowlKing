import 'dart:async';

import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

/// About the time a player takes to swing.
const Duration fakeSwingTime = Duration(milliseconds: 1_000);

/// In rad/s, inside the range measured on real throws.
const double fakeSwingSpeed = 9;

/// Debug builds only, for simulators without a gyroscope.
class FakeThrowDetectorRepository implements ThrowDetectorRepository {
  FakeThrowDetectorRepository({
    this.detects = true,
    this.swingTime = fakeSwingTime,
  });

  final bool detects;
  final Duration swingTime;

  Completer<ThrowDetection>? _detection;
  Timer? _timer;

  @override
  Future<bool> hasGyroscope() async => true;

  @override
  Future<ThrowDetection> detectThrow({void Function(double angle)? onAim}) {
    cancelDetection();
    final detection = Completer<ThrowDetection>();
    _detection = detection;
    onAim?.call(0);
    _timer = Timer(
      swingTime,
      () => _finish(
        detects
            ? const ThrowDetection(
                status: DetectionStatus.detected,
                speed: fakeSwingSpeed,
              )
            : const ThrowDetection(status: DetectionStatus.notDetected),
      ),
    );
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
