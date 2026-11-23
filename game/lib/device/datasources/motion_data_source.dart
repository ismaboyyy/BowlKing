import 'dart:async';

import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Short enough not to miss the peak of a swing.
const Duration samplingPeriod = Duration(milliseconds: 20);

const int _gravitySamples = 5;
const Duration _gravityTimeout = Duration(milliseconds: 500);

class MotionDataSource {
  StreamSubscription<AccelerometerEvent>? _acceleration;
  Completer<({double x, double y, double z})>? _gravity;

  Future<({double x, double y, double z})> readGravity() {
    cancelCalibration();
    final result = Completer<({double x, double y, double z})>();
    _gravity = result;
    var count = 0;
    var (x, y, z) = (0.0, 0.0, 0.0);
    _acceleration = accelerometerEventStream(samplingPeriod: samplingPeriod)
        .timeout(_gravityTimeout)
        .listen(
          (event) {
            x += event.x;
            y += event.y;
            z += event.z;
            if (++count == _gravitySamples) {
              _finishGravity(value: (x: x / count, y: y / count, z: z / count));
            }
          },
          onError: (Object error) => _finishGravity(error: error),
          onDone: () =>
              _finishGravity(error: StateError('No acceleration readings')),
        );
    return result.future;
  }

  void cancelCalibration() =>
      _finishGravity(error: StateError('Calibration cancelled'));

  void _finishGravity({
    ({double x, double y, double z})? value,
    Object? error,
  }) {
    _acceleration?.cancel();
    _acceleration = null;
    final pending = _gravity;
    _gravity = null;
    if (pending == null || pending.isCompleted) return;
    if (value != null) {
      pending.complete(value);
    } else {
      pending.completeError(error!);
    }
  }

  Stream<({double x, double y, double z})> watchAccelerometer() =>
      accelerometerEventStream(samplingPeriod: samplingPeriod)
          .map((event) => (x: event.x, y: event.y, z: event.z));

  Stream<GyroscopeReading> watchGyroscope() {
    return gyroscopeEventStream(samplingPeriod: samplingPeriod).map(
      (event) => GyroscopeReading(
        x: event.x,
        y: event.y,
        z: event.z,
        timestamp: event.timestamp,
      ),
    );
  }
}
