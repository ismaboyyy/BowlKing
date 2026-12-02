import 'dart:async';

import 'package:game/device/datasources/motion_data_source.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/entities/throw_aim.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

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

  _Attempt? _attempt;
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
    final attempt = _Attempt(onAim: onAim, onSpeed: onSpeed);
    _attempt = attempt;
    _subscription = _dataSource
        .watchGyroscope()
        .timeout(window)
        .listen(
          (reading) => _collect(attempt, reading),
          onError: (Object _) => _fail(MotionSensor.gyroscope),
          onDone: () => _fail(MotionSensor.gyroscope),
        );
    unawaited(_prepare(attempt, confirmedAim));
    return attempt.detection.future;
  }

  void _collect(_Attempt attempt, GyroscopeReading reading) {
    if (_attempt != attempt) return;
    final result = attempt.add(reading);
    if (result != null) _finish(result);
  }

  /// Calibrates, waits for the aim to be confirmed, then waits for the swing.
  Future<void> _prepare(_Attempt attempt, Future<double?>? confirmedAim) async {
    try {
      final gravity = await _dataSource.readGravity().timeout(startupWindow);
      if (_attempt != attempt) return;
      attempt.calibrate(gravity);
      double? lockedAngle;
      if (confirmedAim != null) {
        lockedAngle = await confirmedAim;
        if (_attempt != attempt) return;
        if (lockedAngle == null) {
          cancelDetection();
          return;
        }
      }
      if (_attempt != attempt) return;
      attempt.arm(lockedAngle);
      _timer = Timer(timeout, () => _finish(attempt.evaluate()));
    } catch (_) {
      if (_attempt == attempt) _fail(MotionSensor.accelerometer);
    }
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
    final detection = _attempt?.detection;
    _attempt = null;
    return detection;
  }
}

class _Attempt {
  _Attempt({this.onAim, this.onSpeed});

  final void Function(double angle)? onAim;
  final void Function(double speed)? onSpeed;
  final Completer<ThrowDetection> detection = Completer();
  final List<GyroscopeReading> _readings = [];
  ThrowAim? _aim;
  double? _lockedAngle;
  bool _isArmed = false;
  double _reportedSpeed = 0;

  void calibrate(({double x, double y, double z}) gravity) {
    _aim = ThrowAim(gravity);
    onAim?.call(0);
  }

  /// Without a [lockedAngle], the aim keeps following the phone.
  void arm(double? lockedAngle) {
    _lockedAngle = lockedAngle;
    _aim!.lock();
    _isArmed = true;
  }

  /// Null until [reading] completes a throw.
  ThrowDetection? add(GyroscopeReading reading) {
    final aim = _aim;
    if (aim == null) return null;
    final turned = aim.add(reading);
    final angle = _lockedAngle ?? turned;
    if (_lockedAngle == null) onAim?.call(angle);
    // onAim may have cancelled the detection
    if (!_isArmed || detection.isCompleted) return null;
    _readings.add(reading.withAim(angle, side: aim.sideRate(reading)));
    _reportSpeed();
    final result = ThrowDetection.evaluateSwing(_readings, isComplete: false);
    return result.status == DetectionStatus.detected ? result : null;
  }

  ThrowDetection evaluate() => ThrowDetection.evaluateSwing(_readings);

  void _reportSpeed() {
    final speed = ThrowDetection.liveSpeed(_readings);
    if (speed == _reportedSpeed) return;
    _reportedSpeed = speed;
    onSpeed?.call(speed);
  }
}
