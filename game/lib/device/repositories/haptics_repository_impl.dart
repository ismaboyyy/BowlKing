import 'package:game/device/datasources/vibration_data_source.dart';
import 'package:game/domain/repositories/haptics_repository.dart';

/// Long enough to feel in a swinging hand, the gap long enough to count two.
const Duration buzzLength = Duration(milliseconds: 200);
const Duration buzzGap = Duration(milliseconds: 150);

/// Shorter than a buzz, so it reads as an impact and not as a detected throw.
const Duration knockLength = Duration(milliseconds: 100);

class HapticsRepositoryImpl implements HapticsRepository {
  const HapticsRepositoryImpl(this._dataSource);

  final VibrationDataSource _dataSource;

  @override
  Future<void> tap() async {
    try {
      await _dataSource.tap();
    } on Exception {
      // Touch feedback must never block a control.
    }
  }

  @override
  Future<void> confirmThrow() =>
      _dataSource.vibrate([0, buzzLength.inMilliseconds]);

  @override
  Future<void> rejectThrow() => _dataSource.vibrate([
    0,
    buzzLength.inMilliseconds,
    buzzGap.inMilliseconds,
    buzzLength.inMilliseconds,
  ]);

  @override
  Future<void> hitPins() async {
    try {
      await _dataSource.vibrate([0, knockLength.inMilliseconds]);
    } on Exception {
      // The result must show even when the phone cannot vibrate.
    }
  }
}
