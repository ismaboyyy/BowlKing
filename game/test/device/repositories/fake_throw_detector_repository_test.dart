import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/repositories/fake_throw_detector_repository.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

const Duration _shortSwing = Duration(milliseconds: 20);

class _MissingSensors implements ThrowDetectorRepository {
  _MissingSensors(this.missing);

  final Set<MotionSensor> missing;

  @override
  Future<Set<MotionSensor>> findMissingSensors() async => missing;

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) => throw UnimplementedError();

  @override
  void cancelDetection() {}
}

void main() {
  group('FakeThrowDetectorRepository', () {
    test('never misses a motion sensor when it fakes both', () async {
      expect(await FakeThrowDetectorRepository().findMissingSensors(), isEmpty);
    });

    test('reports the real sensors it does not fake', () async {
      final repository = FakeThrowDetectorRepository(
        faked: {MotionSensor.gyroscope},
        sensors: _MissingSensors(MotionSensor.values.toSet()),
      );

      expect(await repository.findMissingSensors(), {
        MotionSensor.accelerometer,
      });
    });

    test('finds a real sensor that is there', () async {
      final repository = FakeThrowDetectorRepository(
        faked: {MotionSensor.accelerometer},
        sensors: _MissingSensors({}),
      );

      expect(await repository.findMissingSensors(), isEmpty);
    });

    test('detects every throw at a fixed speed', () async {
      final repository = FakeThrowDetectorRepository(swingTime: _shortSwing);

      expect(
        await repository.detectThrow(),
        const ThrowDetection(
          status: DetectionStatus.detected,
          speed: fakeSwingSpeed,
        ),
      );
    });

    test('raises the speed to the fixed speed during the swing', () async {
      final repository = FakeThrowDetectorRepository(
        swingTime: _shortSwing * 5,
        speedTick: _shortSwing,
      );
      final speeds = <double>[];

      await repository.detectThrow(onSpeed: speeds.add);

      expect(speeds.length, greaterThan(1));
      expect(speeds, orderedEquals([...speeds]..sort()));
      expect(speeds.last, fakeSwingSpeed);
    });

    test('raises no speed when it detects no throw', () async {
      final repository = FakeThrowDetectorRepository(
        detects: false,
        swingTime: _shortSwing,
      );
      final speeds = <double>[];

      await repository.detectThrow(onSpeed: speeds.add);

      expect(speeds, isEmpty);
    });

    test('detects no throw when asked', () async {
      final repository = FakeThrowDetectorRepository(
        detects: false,
        swingTime: _shortSwing,
      );

      expect(
        await repository.detectThrow(),
        const ThrowDetection(status: DetectionStatus.notDetected),
      );
    });

    test('ends as cancelled when cancelled', () async {
      final repository = FakeThrowDetectorRepository();

      final detection = repository.detectThrow();
      repository.cancelDetection();

      expect(
        await detection,
        const ThrowDetection(status: DetectionStatus.cancelled),
      );
    });
  });
}
