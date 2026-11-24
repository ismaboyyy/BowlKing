import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/vibration_data_source.dart';
import 'package:game/device/repositories/haptics_repository_impl.dart';

class _FakeVibrationDataSource implements VibrationDataSource {
  final List<List<int>> patterns = [];
  int taps = 0;
  bool fails = false;

  @override
  Future<void> tap() async {
    if (fails) throw StateError('Vibrator unavailable');
    taps++;
  }

  @override
  Future<void> vibrate(List<int> pattern) async {
    if (fails) throw StateError('Vibrator unavailable');
    patterns.add(pattern);
  }
}

int _buzzCount(List<int> pattern) =>
    pattern.indexed.where((entry) => entry.$1.isOdd && entry.$2 > 0).length;

void main() {
  group('HapticsRepositoryImpl', () {
    test('a tap forwards one light tick', () async {
      final dataSource = _FakeVibrationDataSource();
      await HapticsRepositoryImpl(dataSource).tap();
      expect(dataSource.taps, 1);
      expect(dataSource.patterns, isEmpty);
    });

    test('a failed tick does not block the control', () async {
      final dataSource = _FakeVibrationDataSource()..fails = true;
      await expectLater(HapticsRepositoryImpl(dataSource).tap(), completes);
    });

    test('a confirmed throw buzzes once', () async {
      final dataSource = _FakeVibrationDataSource();

      await HapticsRepositoryImpl(dataSource).confirmThrow();

      expect(dataSource.patterns, hasLength(1));
      expect(_buzzCount(dataSource.patterns.single), 1);
    });

    test('a rejected throw buzzes twice with a gap', () async {
      final dataSource = _FakeVibrationDataSource();

      await HapticsRepositoryImpl(dataSource).rejectThrow();

      final pattern = dataSource.patterns.single;
      expect(_buzzCount(pattern), 2);
      expect(pattern[2], greaterThan(0));
    });

    test('a pin hit knocks once, shorter than the throw buzz', () async {
      final dataSource = _FakeVibrationDataSource();
      final repository = HapticsRepositoryImpl(dataSource);

      await repository.hitPins();
      await repository.confirmThrow();

      final [knock, buzz] = dataSource.patterns;
      expect(_buzzCount(knock), 1);
      expect(knock.last, lessThan(buzz.last));
    });

    test('a failed pin hit does not block the result', () async {
      final dataSource = _FakeVibrationDataSource()..fails = true;
      await expectLater(HapticsRepositoryImpl(dataSource).hitPins(), completes);
    });
  });
}
