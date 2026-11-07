import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/audio_data_source.dart';

void main() {
  group('buildAudioContext', () {
    test('plays as a game on Android, so headphones take the sound', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      expect(buildAudioContext().android.usageType, AndroidUsageType.game);
    });

    test('is ambient on iOS, so the silent switch mutes the game', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      expect(buildAudioContext().iOS.category, AVAudioSessionCategory.ambient);
    });
  });
}
