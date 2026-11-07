import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/vibration_data_source.dart';
import 'package:game/device/repositories/haptics_repository_impl.dart';

class _FakeVibrationDataSource implements VibrationDataSource {
  final List<List<int>> patterns = [];

  @override
  Future<void> vibrate(List<int> pattern) async => patterns.add(pattern);
}

int _buzzCount(List<int> pattern) =>
    pattern.indexed.where((entry) => entry.$1.isOdd && entry.$2 > 0).length;

void main() {
  group('HapticsRepositoryImpl', () {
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
  });
}
