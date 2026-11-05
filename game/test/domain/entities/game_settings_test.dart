import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';

void main() {
  test('defaults match Home', () {
    final settings = GameSettings();
    expect(settings.laneGuides, isTrue);
    expect(settings.pinCount, 10);
    expect(settings.frameCount, 10);
  });

  test('accepts every supported combination', () {
    for (final pins in pinCounts) {
      for (var frames = 1; frames <= 10; frames++) {
        expect(GameSettings(pinCount: pins, frameCount: frames).pinCount, pins);
      }
    }
  });

  test('rejects unsupported pins and frames', () {
    for (final pins in [-1, 0, 2, 4, 11]) {
      expect(() => GameSettings(pinCount: pins), throwsArgumentError);
    }
    for (final frames in [-1, 0, 11]) {
      expect(() => GameSettings(frameCount: frames), throwsArgumentError);
    }
  });

  test('copy preserves the original and compares by value', () {
    final original = GameSettings();
    final changed = original.copyWith(laneGuides: false, pinCount: 3);
    expect(original, GameSettings());
    expect(changed, GameSettings(laneGuides: false, pinCount: 3));
    expect(changed.copyWith(frameCount: 1).frameCount, 1);
  });
}
