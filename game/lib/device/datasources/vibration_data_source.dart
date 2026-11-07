import 'package:vibration/vibration.dart';

class VibrationDataSource {
  /// [pattern] is the delay before the first buzz, then buzz and pause times in turn. Does nothing on a device without a vibrator.
  /// `[0, 200, 150, 200]` starts immediately, buzzes 200, pauses 150, buzzes 200.
  Future<void> vibrate(List<int> pattern) async {
    if (!await Vibration.hasVibrator()) return;
    await Vibration.vibrate(pattern: pattern);
  }
}
