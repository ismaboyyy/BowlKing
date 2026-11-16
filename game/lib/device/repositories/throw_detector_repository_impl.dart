import 'dart:async';

import 'package:game/device/datasources/gyroscope_data_source.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class ThrowDetectorRepositoryImpl implements ThrowDetectorRepository {
  ThrowDetectorRepositoryImpl(
    this._dataSource, {
    this.timeout = swingTimeout,
    this.window = readingWindow,
    this.startupWindow = gyroscopeStartupWindow,
  });

  final GyroscopeDataSource _dataSource;
  final Duration timeout;
  final Duration window;
  final Duration startupWindow;

  Completer<ThrowDetection>? _detection;
  StreamSubscription<GyroscopeReading>? _subscription;
  Timer? _timer;

  @override
  Future<bool> hasGyroscope() async {
    try {
      await _dataSource.watchGyroscope().timeout(startupWindow).first;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<ThrowDetection> detectThrow() {
    cancelDetection();
    final detection = Completer<ThrowDetection>();
    _detection = detection;
    final readings = <GyroscopeReading>[];

    _subscription = _dataSource
        .watchGyroscope()
        .timeout(window)
        .listen(
          (reading) {
            readings.add(reading);
            final result = ThrowDetection.evaluateSwing(readings);
            if (result.status == DetectionStatus.detected) _finish(result);
          },
          onError: (Object _) => _fail(),
          onDone: _fail,
        );
    _timer = Timer(
      timeout,
      () => _finish(ThrowDetection.evaluateSwing(readings)),
    );
    return detection.future;
  }

  @override
  void cancelDetection() {
    _finish(const ThrowDetection(status: DetectionStatus.cancelled));
  }

  void _finish(ThrowDetection result) {
    final detection = _stop();
    if (detection != null && !detection.isCompleted) detection.complete(result);
  }

  void _fail() {
    final detection = _stop();
    if (detection != null && !detection.isCompleted) {
      detection.completeError(const GyroscopeUnavailableException());
    }
  }

  Completer<ThrowDetection>? _stop() {
    _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
    _timer = null;
    final detection = _detection;
    _detection = null;
    return detection;
  }
}
