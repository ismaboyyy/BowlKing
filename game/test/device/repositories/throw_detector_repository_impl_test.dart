import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/motion_data_source.dart';
import 'package:game/device/repositories/throw_detector_repository_impl.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class _FakeMotionDataSource implements MotionDataSource {
  final controller = StreamController<GyroscopeReading>.broadcast();
  Completer<({double x, double y, double z})>? gravity;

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
  x: 5,
  y: 0,
  z: 0,
  timestamp: _start,
);
final GyroscopeReading _forwardSwing = GyroscopeReading(
  x: -10,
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

const Duration _shortWait = Duration(milliseconds: 30);
const Duration _longWait = Duration(milliseconds: 10_000);

GyroscopeReading _at(int time, double rate) => GyroscopeReading(
  x: rate,
  y: 0,
  z: 0,
  timestamp: _start.add(Duration(milliseconds: time)),
);

void main() {
  late _FakeMotionDataSource dataSource;

  setUp(() => dataSource = _FakeMotionDataSource());
  tearDown(() => dataSource.controller.close());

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
    test('failed acceleration calibration allows a retry', () async {
      dataSource.gravity = Completer()
        ..completeError(StateError('No acceleration'));
      final result = await buildRepository().detectThrow();
      expect(result.status, DetectionStatus.notDetected);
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
          throwsA(isA<GyroscopeUnavailableException>()),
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
          throwsA(isA<GyroscopeUnavailableException>()),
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
        throwsA(isA<GyroscopeUnavailableException>()),
      );
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('a stream error means no gyroscope', () async {
      final repository = buildRepository();

      final detection = repository.detectThrow();
      dataSource.controller.addError(Exception('sensor failed'));

      await expectLater(
        detection,
        throwsA(isA<GyroscopeUnavailableException>()),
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

  group('hasGyroscope', () {
    test(
      'allows the sensor to start after the regular reading window',
      () async {
        final repository = ThrowDetectorRepositoryImpl(dataSource);
        final found = repository.hasGyroscope();

        await Future<void>.delayed(const Duration(milliseconds: 600));
        dataSource.controller.add(_weakSwing);

        expect(await found, isTrue);
        await pumpEventQueue();
        expect(dataSource.controller.hasListener, isFalse);
      },
    );

    test('is true when a reading arrives', () async {
      final repository = buildRepository();

      final found = repository.hasGyroscope();
      dataSource.controller.add(_weakSwing);

      expect(await found, isTrue);
      await pumpEventQueue();
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('is false when no reading arrives within the window', () async {
      final repository = buildRepository(startupWindow: _shortWait);

      expect(await repository.hasGyroscope(), isFalse);
      await pumpEventQueue();
      expect(dataSource.controller.hasListener, isFalse);
    });

    test('is false on a stream error', () async {
      final repository = buildRepository();

      final found = repository.hasGyroscope();
      dataSource.controller.addError(Exception('sensor failed'));

      expect(await found, isFalse);
      await pumpEventQueue();
      expect(dataSource.controller.hasListener, isFalse);
    });
  });
}
