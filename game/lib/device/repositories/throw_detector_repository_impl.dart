import 'dart:async';
import 'dart:developer';

import 'package:game/device/datasources/motion_data_source.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/entities/throw_aim.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

const bool _traceThrow = bool.fromEnvironment('TRACE_THROW');

class ThrowDetectorRepositoryImpl implements ThrowDetectorRepository {
  ThrowDetectorRepositoryImpl(
    this._dataSource, {
    this.timeout = swingTimeout,
    this.window = readingWindow,
    this.startupWindow = sensorStartupWindow,
  });

  final MotionDataSource _dataSource;
  final Duration timeout;
  final Duration window;
  final Duration startupWindow;

  Completer<ThrowDetection>? _detection;
  StreamSubscription<GyroscopeReading>? _subscription;
  Timer? _timer;

  @override
  Future<Set<MotionSensor>> findMissingSensors() async {
    final (gyroscope, accelerometer) = await (
      _sends(_dataSource.watchGyroscope()),
      _sends(_dataSource.watchAccelerometer()),
    ).wait;
    return {
      if (!gyroscope) MotionSensor.gyroscope,
      if (!accelerometer) MotionSensor.accelerometer,
    };
  }

  Future<bool> _sends(Stream<Object> readings) async {
    try {
      await readings.timeout(startupWindow).first;
      return true;
    } catch (_) {
      return false;
    }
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
    final readings = <GyroscopeReading>[];
    ThrowAim? aim;
    double? lockedAngle;
    var armed = false;
    var reportedSpeed = 0.0;

    void finish(ThrowDetection result) {
      if (_traceThrow && result.status == DetectionStatus.detected) {
        final angles = ThrowDetection.measureFollowThrough(readings);
        if (angles != null) {
          log(
            'Backswing: ${angles.backswingDegrees.toStringAsFixed(1)} degrees, '
            'follow-through: ${angles.followThroughDegrees.toStringAsFixed(1)} degrees',
            name: 'BowlKing',
          );
        }
      }
      _finish(result);
    }

    void collect(GyroscopeReading reading) {
      if (_detection != detection) return;
      final tracker = aim;
      if (tracker == null) return;
      final turned = tracker.add(reading);
      final angle = lockedAngle ?? turned;
      if (lockedAngle == null) onAim?.call(angle);
      if (!armed || _detection != detection) return;
      readings.add(reading.withAim(angle, side: tracker.sideRate(reading)));
      final speed = ThrowDetection.liveSpeed(readings);
      if (speed != reportedSpeed) {
        reportedSpeed = speed;
        onSpeed?.call(speed);
      }
      final result = ThrowDetection.evaluateSwing(readings, isComplete: false);
      if (result.status == DetectionStatus.detected) finish(result);
    }

    _subscription = _dataSource
        .watchGyroscope()
        .timeout(window)
        .listen(
          collect,
          onError: (Object _) => _fail(MotionSensor.gyroscope),
          onDone: () => _fail(MotionSensor.gyroscope),
        );
    unawaited(() async {
      try {
        final gravity = await _dataSource.readGravity().timeout(startupWindow);
        if (_detection != detection) return;
        aim = ThrowAim(gravity);
        onAim?.call(0);
        if (confirmedAim != null) {
          lockedAngle = await confirmedAim;
          if (_detection != detection) return;
          if (lockedAngle == null) {
            cancelDetection();
            return;
          }
        }
        if (_detection != detection) return;
        aim!.lock();
        armed = true;
        _timer = Timer(
          timeout,
          () => finish(ThrowDetection.evaluateSwing(readings)),
        );
      } catch (_) {
        if (_detection == detection) _fail(MotionSensor.accelerometer);
      }
    }());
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

  void _fail(MotionSensor sensor) {
    final detection = _stop();
    if (detection != null && !detection.isCompleted) {
      detection.completeError(MotionSensorUnavailableException({sensor}));
    }
  }

  Completer<ThrowDetection>? _stop() {
    _dataSource.cancelCalibration();
    _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
    _timer = null;
    final detection = _detection;
    _detection = null;
    return detection;
  }
}
