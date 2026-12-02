import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

const Duration tapLength = Duration(milliseconds: 10);
const int tapAmplitude = 96;

/// The plugin's intensity scale goes from 0 to 255.
const int _fullStrength = 255;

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
  Future<void> vibrate(List<int> pattern) async {
    if (!await Vibration.hasVibrator()) return;
    // iOS fails a pattern that starts with 0 unless intensities are given.
    await Vibration.vibrate(
      pattern: pattern,
      intensities: [
        for (var i = 0; i < pattern.length; i++) i.isEven ? 0 : _fullStrength,
      ],
    );
  }
}
