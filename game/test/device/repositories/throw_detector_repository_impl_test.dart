import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/motion_data_source.dart';
import 'package:game/device/repositories/throw_detector_repository_impl.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class _FakeMotionDataSource implements MotionDataSource {
  final controller = StreamController<GyroscopeReading>.broadcast();
  final accelerometer =
      StreamController<({double x, double y, double z})>.broadcast();
  Completer<({double x, double y, double z})>? gravity;

  @override
  Stream<({double x, double y, double z})> watchAccelerometer() =>
      accelerometer.stream;

  @override
  Future<({double x, double y, double z})> readGravity() =>
      gravity?.future ?? Future.value((x: 0.0, y: 0.0, z: 9.81));

  @override
  void cancelCalibration() {}

  @override
  Stream<GyroscopeReading> watchGyroscope() => controller.stream;
}

final DateTime _start = DateTime(2026, 10, 29);
final GyroscopeReading _backswing = GyroscopeReading(
  x: -5,
  y: 0,
  z: 0,
  timestamp: _start,
);
final GyroscopeReading _forwardSwing = GyroscopeReading(
  x: 10,
  y: 0,
  z: 0,
  timestamp: _start.add(const Duration(milliseconds: 700)),
);
final GyroscopeReading _weakSwing = GyroscopeReading(
  x: 0.5,
  y: 0,
  z: 0,
  timestamp: _start,
);

const ({double x, double y, double z}) _still = (x: 0, y: 0, z: 9.81);

const Duration _shortWait = Duration(milliseconds: 30);
const Duration _longWait = Duration(milliseconds: 10_000);

/// A positive [rate] takes the arm back, a negative one forward.
GyroscopeReading _at(int time, double rate) => GyroscopeReading(
  x: -rate,
  y: 0,
  z: 0,
  timestamp: _start.add(Duration(milliseconds: time)),
);

void main() {
  late _FakeMotionDataSource dataSource;

  setUp(() => dataSource = _FakeMotionDataSource());
  tearDown(() {
    dataSource.controller.close();
    dataSource.accelerometer.close();
  });

  ThrowDetectorRepositoryImpl buildRepository({
    Duration timeout = _longWait,
    Duration window = _longWait,
    Duration startupWindow = _longWait,
  }) => ThrowDetectorRepositoryImpl(
    dataSource,
    timeout: timeout,
    window: window,
    startupWindow: startupWindow,
  );

  group('detectThrow', () {
    test(
      'ignores swings before confirmation and uses the locked aim',
      () async {
        final confirmation = Completer<double?>();
        final angles = <double>[];
        final repository = buildRepository();
        final detection = repository.detectThrow(
          onAim: angles.add,
          confirmedAim: confirmation.future,
        );
        var completed = false;
        unawaited(detection.then((_) => completed = true));
        await pumpEventQueue();
        dataSource.controller.add(_backswing);
        dataSource.controller.add(_at(600, -10));
        dataSource.controller.add(_at(620, 0));
        dataSource.controller.add(_at(700, 0));
        await pumpEventQueue();
        expect(completed, isFalse);
        expect(angles, isNotEmpty);

        confirmation.complete(-0.25);
        await pumpEventQueue();
        final aimUpdates = angles.length;
        dataSource.controller.add(_at(800, 5));
        dataSource.controller.add(_at(1_400, -10));
        dataSource.controller.add(_at(1_420, 0));
        dataSource.controller.add(_at(1_500, 0));
        final result = await detection.timeout(_shortWait);
        expect(result.status, DetectionStatus.detected);
        expect(result.aimAngle, -0.25);
        expect(angles, hasLength(aimUpdates));
      },
    );

    test(
      'reports the rising peak speed only after the aim is locked',
      () async {
        final confirmation = Completer<double?>();
        final speeds = <double>[];
        final detection = buildRepository().detectThrow(
          onSpeed: speeds.add,
          confirmedAim: confirmation.future,
        );
        await pumpEventQueue();
        dataSource.controller.add(_at(0, 5));
        dataSource.controller.add(_at(20, -10));
        await pumpEventQueue();
        expect(speeds, isEmpty);

        confirmation.complete(0);
        await pumpEventQueue();
        dataSource.controller.add(_at(800, 5));
        dataSource.controller.add(_at(1_400, -2));
        dataSource.controller.add(_at(1_420, -10));
        dataSource.controller.add(_at(1_440, -8));
        dataSource.controller.add(_at(1_520, -7));

        expect((await detection).speed, 10);
        expect(speeds, [10]);
      },
    );

    test('reports no speed for a swing that is not a throw', () async {
      final speeds = <double>[];
      final repository = buildRepository(timeout: _shortWait);
      final detection = repository.detectThrow(onSpeed: speeds.add);
      dataSource.controller.add(_weakSwing);
      dataSource.controller.add(_weakSwing);

      expect((await detection).status, DetectionStatus.notDetected);
      expect(speeds, isEmpty);
    });

    test(
      'a forward swing that is too weak raises nothing and is missed',
      () async {
        final speeds = <double>[];
        final repository = buildRepository(timeout: _shortWait);
        final detection = repository.detectThrow(onSpeed: speeds.add);
        await pumpEventQueue();
        dataSource.controller.add(_at(0, 5));
        dataSource.controller.add(_at(600, -(forwardThreshold - 1)));

        expect((await detection).status, DetectionStatus.notDetected);
        expect(speeds, isEmpty);
      },
    );

    test('a backwards swing is not detected', () async {
      final repository = buildRepository(timeout: _shortWait);
      final detection = repository.detectThrow();
      await pumpEventQueue();
      dataSource.controller.add(_at(0, -5));
      dataSource.controller.add(_at(600, 10));
      dataSource.controller.add(_at(620, 8));
      dataSource.controller.add(_at(720, 7));

      expect((await detection).status, DetectionStatus.notDetected);
    });

    test('a swing judged backwards late gives way to a weaker one', () async {
      GyroscopeReading turn(int time, {double x = 0, double z = 0}) =>
          GyroscopeReading(
            x: x,
            y: 0,
            z: z,
            timestamp: _start.add(Duration(milliseconds: time)),
          );
      final speeds = <double>[];
      final repository = buildRepository(timeout: _shortWait);
      final detection = repository.detectThrow(onSpeed: speeds.add);
      await pumpEventQueue();
      // Starts sideways, then turns out to go backwards
      dataSource.controller.add(turn(0, z: 5));
      dataSource.controller.add(turn(20, z: -8));
      dataSource.controller.add(turn(40, x: -20, z: -7));
      // A weaker sideways throw after a pause
      dataSource.controller.add(turn(1_400));
      dataSource.controller.add(turn(1_420, z: 5));
      dataSource.controller.add(turn(1_440, z: -6));

      expect((await detection).speed, closeTo(6, 1e-9));
      expect(speeds, [8, 0, 6]);
    });

    test('motion during calibration cannot start a throw', () async {
      final calibration = dataSource.gravity = Completer();
      final repository = buildRepository();
      final angles = <double>[];
      final detection = repository.detectThrow(onAim: angles.add);
      dataSource.controller.add(_backswing);
      await pumpEventQueue();
      expect(angles, isEmpty);

      calibration.complete((x: 0.0, y: 0.0, z: 9.81));
      await pumpEventQueue();
      expect(angles, [0]);
      var completed = false;
      unawaited(detection.then((_) => completed = true));
      dataSource.controller.add(_at(600, -10));
      dataSource.controller.add(_at(620, 0));
      dataSource.controller.add(_at(700, 0));
      await pumpEventQueue();
      expect(completed, isFalse);
      repository.cancelDetection();
      expect((await detection).status, DetectionStatus.cancelled);
    });

    test('failed calibration means no accelerometer', () async {
      dataSource.gravity = Completer()
        ..completeError(StateError('No acceleration'));
      await expectLater(
        buildRepository().detectThrow(),
        throwsA(
          isA<MotionSensorUnavailableException>().having(
            (error) => error.missing,
            'missing',
            {MotionSensor.accelerometer},
          ),
        ),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('live heading reaches the throw at its forward peak', () async {
      final repository = buildRepository();
      final angles = <double>[];
      final detection = repository.detectThrow(onAim: angles.add);
      await pumpEventQueue();
      dataSource.controller.add(_at(0, 0));
      dataSource.controller.add(
        GyroscopeReading(
          x: 0,
          y: 0,
          z: -2,
          timestamp: _start.add(const Duration(milliseconds: 100)),
        ),
      );
      dataSource.controller.add(_at(200, 5));
      dataSource.controller.add(_at(800, -6));
      dataSource.controller.add(_at(820, -10));
      dataSource.controller.add(_at(840, -8));
      dataSource.controller.add(_at(920, -7));
      final result = await detection;
      expect(angles.any((angle) => angle > 0.1), isTrue);
      expect(result.aimAngle, closeTo(0.2, 1e-9));
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('cancelled calibration cannot publish a late direction', () async {
      dataSource.gravity = Completer();
      final repository = buildRepository();
      final angles = <double>[];
      final detection = repository.detectThrow(onAim: angles.add);
      repository.cancelDetection();
      dataSource.gravity!.complete((x: 0.0, y: 0.0, z: 9.81));
      expect((await detection).status, DetectionStatus.cancelled);
      await pumpEventQueue();
      expect(angles, isEmpty);
    });

    test('an upright grip calibrates and detects the throw', () async {
      dataSource.gravity = Completer()..complete((x: 0.0, y: 9.81, z: 0.0));
      final angles = <double>[];
      final detection = buildRepository().detectThrow(onAim: angles.add);
      await pumpEventQueue();
      expect(angles, [0]);
      expect(dataSource.controller.hasListener, isTrue);
      dataSource.controller.add(_backswing);
      dataSource.controller.add(_at(600, -10));
      dataSource.controller.add(_at(620, -8));
      dataSource.controller.add(_at(700, -7));
      final result = await detection;
      expect(result.status, DetectionStatus.detected);
      expect(dataSource.controller.hasListener, isFalse);
    });

    test(
      'waits for the forward peak instead of the first threshold crossing',
      () async {
        final repository = buildRepository();
        var completed = false;
        final detection = repository.detectThrow()
          ..then((_) => completed = true);
        dataSource.controller.add(_backswing);
        dataSource.controller.add(_at(600, -6));
        await pumpEventQueue();
        expect(completed, isFalse);

        dataSource.controller.add(_at(620, -10));
        dataSource.controller.add(_at(640, -8));
        dataSource.controller.add(_at(720, -7));

        expect(
          await detection,
          const ThrowDetection(status: DetectionStatus.detected, speed: 10),
        );
        expect(dataSource.controller.hasListener, isFalse);
      },
    );

    test(
      'a backswing then a forward swing is detected and stops listening',
      () async {
        final repository = buildRepository();

        final detection = repository.detectThrow();
        dataSource.controller.add(_backswing);
        dataSource.controller.add(_forwardSwing);
        dataSource.controller.add(_at(720, -8));
        dataSource.controller.add(_at(800, -7));

        expect(
          await detection,
          const ThrowDetection(status: DetectionStatus.detected, speed: 10),
        );
        expect(dataSource.controller.hasListener, isFalse);
      },
    );

    test('no throw motion before the timeout is not detected', () async {
      final repository = buildRepository(timeout: _shortWait);

      final detection = repository.detectThrow();
      dataSource.controller.add(_weakSwing);
      dataSource.controller.add(_weakSwing);

      expect(
        await detection,
        const ThrowDetection(status: DetectionStatus.notDetected),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('the overall timeout returns the best measured valid throw', () async {
      final repository = buildRepository(timeout: _shortWait);
      final detection = repository.detectThrow();
      dataSource.controller.add(_backswing);
      dataSource.controller.add(_at(600, -6));
      dataSource.controller.add(_at(620, -10));
      expect(
        await detection,
        const ThrowDetection(status: DetectionStatus.detected, speed: 10),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('cancel during peak measurement still counts no throw', () async {
      final repository = buildRepository();
      final detection = repository.detectThrow();
      dataSource.controller.add(_backswing);
      dataSource.controller.add(_at(600, -6));
      await pumpEventQueue();
      repository.cancelDetection();
      expect(
        await detection,
        const ThrowDetection(status: DetectionStatus.cancelled),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test(
      'losing readings during peak measurement reports no gyroscope',
      () async {
        final repository = buildRepository(window: _shortWait);
        final detection = repository.detectThrow();
        final assertion = expectLater(
          detection,
          throwsA(isA<MotionSensorUnavailableException>()),
        );
        dataSource.controller.add(_backswing);
        dataSource.controller.add(_at(600, -6));
        await assertion;
        expect(dataSource.controller.hasListener, isFalse);
      },
    );

    test(
      'a stream error during peak measurement reports no gyroscope',
      () async {
        final repository = buildRepository();
        final detection = repository.detectThrow();
        final assertion = expectLater(
          detection,
          throwsA(isA<MotionSensorUnavailableException>()),
        );
        dataSource.controller.add(_backswing);
        dataSource.controller.add(_at(600, -6));
        dataSource.controller.addError(Exception('sensor failed'));
        await assertion;
        expect(dataSource.controller.hasListener, isFalse);
      },
    );

    test('no reading within the window means no gyroscope', () async {
      final repository = buildRepository(window: _shortWait);

      await expectLater(
        repository.detectThrow(),
        throwsA(isA<MotionSensorUnavailableException>()),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('a stream error means no gyroscope', () async {
      final repository = buildRepository();

      final detection = repository.detectThrow();
      dataSource.controller.addError(Exception('sensor failed'));

      await expectLater(
        detection,
        throwsA(
          isA<MotionSensorUnavailableException>().having(
            (error) => error.missing,
            'missing',
            {MotionSensor.gyroscope},
          ),
        ),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('cancelDetection ends as cancelled at once', () async {
      final repository = buildRepository();

      final detection = repository.detectThrow();
      dataSource.controller.add(_weakSwing);
      repository.cancelDetection();

      expect(dataSource.controller.hasListener, isFalse);
      expect(
        await detection,
        const ThrowDetection(status: DetectionStatus.cancelled),
      );
    });

    test('a reading after cancel changes nothing', () async {
      final repository = buildRepository();

      final detection = repository.detectThrow();
      repository.cancelDetection();
      dataSource.controller.add(_backswing);
      dataSource.controller.add(_forwardSwing);

      expect(
        await detection,
        const ThrowDetection(status: DetectionStatus.cancelled),
      );
    });
  });

  group('findMissingSensors', () {
    Future<void> expectNoListener() async {
      await pumpEventQueue();
      expect(dataSource.controller.hasListener, isFalse);
      expect(dataSource.accelerometer.hasListener, isFalse);
    }

    test(
      'allows the sensors to start after the regular reading window',
      () async {
        final repository = ThrowDetectorRepositoryImpl(dataSource);
        final missing = repository.findMissingSensors();

        await Future<void>.delayed(const Duration(milliseconds: 600));
        dataSource.controller.add(_weakSwing);
        dataSource.accelerometer.add(_still);

        expect(await missing, isEmpty);
        await expectNoListener();
      },
    );

    test('is empty when both sensors send a reading', () async {
      final missing = buildRepository().findMissingSensors();
      dataSource.controller.add(_weakSwing);
      dataSource.accelerometer.add(_still);

      expect(await missing, isEmpty);
      await expectNoListener();
    });

    test('names the gyroscope when only it stays silent', () async {
      final repository = buildRepository(startupWindow: _shortWait);
      final missing = repository.findMissingSensors();
      dataSource.accelerometer.add(_still);

      expect(await missing, {MotionSensor.gyroscope});
      await expectNoListener();
    });

    test('names the accelerometer when only it stays silent', () async {
      final repository = buildRepository(startupWindow: _shortWait);
      final missing = repository.findMissingSensors();
      dataSource.controller.add(_weakSwing);

      expect(await missing, {MotionSensor.accelerometer});
      await expectNoListener();
    });

    test('names both when no reading arrives within the window', () async {
      final repository = buildRepository(startupWindow: _shortWait);

      expect(await repository.findMissingSensors(), {
        MotionSensor.gyroscope,
        MotionSensor.accelerometer,
      });
      await expectNoListener();
    });

    test('counts a stream error as missing', () async {
      final missing = buildRepository().findMissingSensors();
      dataSource.controller.add(_weakSwing);
      dataSource.accelerometer.addError(Exception('sensor failed'));

      expect(await missing, {MotionSensor.accelerometer});
      await expectNoListener();
    });
  });
}
