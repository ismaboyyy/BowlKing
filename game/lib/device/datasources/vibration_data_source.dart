import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

const Duration tapLength = Duration(milliseconds: 10);
const int tapAmplitude = 96;

class VibrationDataSource {
  Future<void> tap() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      await HapticFeedback.selectionClick();
      return;
    }
    if (!await Vibration.hasVibrator()) return;
    await Vibration.vibrate(
      duration: tapLength.inMilliseconds,
      amplitude: tapAmplitude,
    );
  }

  /// [pattern] is the delay before the first buzz, then buzz and pause times in turn. Does nothing on a device without a vibrator.
  /// `[0, 200, 150, 200]` starts immediately, buzzes 200, pauses 150, buzzes 200.
  Future<void> vibrate(List<int> pattern) async {
    if (!await Vibration.hasVibrator()) return;
    await Vibration.vibrate(pattern: pattern);
  }
}
