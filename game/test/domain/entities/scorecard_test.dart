import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/scorecard.dart';

Scorecard _play(List<int> balls, {int pins = 10, int frames = 10}) {
  var scorecard = Scorecard(GameSettings(pinCount: pins, frameCount: frames));
  for (final ball in balls) {
    scorecard = scorecard.addBall(ball);
  }
  return scorecard;
}

void main() {
  group('Scorecard', () {
    test('starts at frame 1, ball 1, with empty totals', () {
      final scorecard = _play([]);
      expect(scorecard.frames, hasLength(10));
      expect(scorecard.currentFrame, 0);
      expect(scorecard.currentBall, 1);
      expect(scorecard.isOver, isFalse);
      expect(scorecard.runningTotals, List.filled(10, null));
    });

    test('a gutter game scores 0', () {
      final scorecard = _play(List.filled(20, 0));
      expect(scorecard.isOver, isTrue);
      expect(scorecard.runningTotals.last, 0);
    });

    test('a perfect game scores 300', () {
      final scorecard = _play(List.filled(12, 10));
      expect(scorecard.isOver, isTrue);
      expect(scorecard.runningTotals, [
        30,
        60,
        90,
        120,
        150,
        180,
        210,
        240,
        270,
        300,
      ]);
    });

    test('all 5 then spare, with a last 5, scores 150', () {
      final scorecard = _play(List.filled(21, 5));
      expect(scorecard.isOver, isTrue);
      expect(scorecard.runningTotals.last, 150);
    });

    test('a strike adds the next two balls, a spare the next one', () {
      final scorecard = _play([10, 3, 4, 6, 4, 2]);
      expect(scorecard.runningTotals.take(4), [17, 24, 36, null]);
    });

    test('a total stays empty until its bonus balls are thrown', () {
      expect(_play([10]).runningTotals.first, isNull);
      expect(_play([10, 10]).runningTotals.first, isNull);
      expect(_play([10, 10, 10]).runningTotals.take(2), [30, null]);
      expect(_play([6, 4]).runningTotals.first, isNull);
      expect(_play([6, 4, 0]).runningTotals.first, 10);
      expect(_play([6]).runningTotals.first, isNull);
    });

    test('follows the current frame and ball', () {
      expect(_play([7]).currentFrame, 0);
      expect(_play([7]).currentBall, 2);
      expect(_play([10]).currentFrame, 1);
      expect(_play([10]).currentBall, 1);
    });

    test('the last frame shows ball 3 for a bonus ball', () {
      final scorecard = _play([...List.filled(18, 0), 10, 10]);
      expect(scorecard.currentFrame, 9);
      expect(scorecard.currentBall, 3);
      expect(scorecard.isOver, isFalse);
    });

    test('a 1 frame game works like a last frame', () {
      final scorecard = _play([10, 10, 10], frames: 1);
      expect(scorecard.isOver, isTrue);
      expect(scorecard.runningTotals, [30]);
    });

    test('scores 1 and 3 pins with the same rules', () {
      expect(_play([1, 0, 1, 0, 0], pins: 1, frames: 3).runningTotals, [
        2,
        3,
        3,
      ]);
      expect(_play([2, 1, 3, 0, 0], pins: 3, frames: 2).runningTotals, [6, 9]);
    });

    test('the highest score is 3 x pins x frames', () {
      for (final pins in pinCounts) {
        for (var frames = minFrameCount; frames <= maxFrameCount; frames++) {
          final scorecard = _play(
            List.filled(frames + 2, pins),
            pins: pins,
            frames: frames,
          );
          expect(scorecard.isOver, isTrue);
          expect(scorecard.runningTotals.last, 3 * pins * frames);
        }
      }
    });

    test('rejects too many pins and a ball after the game is over', () {
      expect(() => _play([7]).addBall(4), throwsArgumentError);
      expect(() => _play(List.filled(20, 0)).addBall(0), throwsStateError);
    });

    test('is started once a ball is thrown, even with no pin down', () {
      expect(_play([]).isStarted, isFalse);
      expect(_play([0]).isStarted, isTrue);
    });

    test('adding a ball keeps the original', () {
      final original = _play([]);
      original.addBall(5);
      expect(original, _play([]));
    });
  });
}
