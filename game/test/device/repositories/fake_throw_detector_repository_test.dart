import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/repositories/fake_throw_detector_repository.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/throw_detection.dart';

const Duration _shortSwing = Duration(milliseconds: 20);

void main() {
  group('FakeThrowDetectorRepository', () {
    test('always has a gyroscope', () async {
      expect(await FakeThrowDetectorRepository().hasGyroscope(), isTrue);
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
