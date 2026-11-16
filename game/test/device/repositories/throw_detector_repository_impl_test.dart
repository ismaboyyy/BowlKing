import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/gyroscope_data_source.dart';
import 'package:game/device/repositories/throw_detector_repository_impl.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class _FakeGyroscopeDataSource implements GyroscopeDataSource {
  final controller = StreamController<GyroscopeReading>.broadcast();

  @override
  Stream<GyroscopeReading> watchGyroscope() => controller.stream;
}

final DateTime _start = DateTime(2026, 10, 29);
final GyroscopeReading _backswing = GyroscopeReading(
  x: 0,
  y: 0,
  z: 5,
  timestamp: _start,
);
final GyroscopeReading _forwardSwing = GyroscopeReading(
  x: 0,
  y: 0,
  z: -10,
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

void main() {
  late _FakeGyroscopeDataSource dataSource;

  setUp(() => dataSource = _FakeGyroscopeDataSource());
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
    test(
      'a backswing then a forward swing is detected and stops listening',
      () async {
        final repository = buildRepository();

        final detection = repository.detectThrow();
        dataSource.controller.add(_backswing);
        dataSource.controller.add(_forwardSwing);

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
