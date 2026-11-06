import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/frame.dart';

Frame _play(List<int> balls, {int pins = 10, bool last = false}) {
  var frame = Frame(pinCount: pins, isLast: last);
  for (final ball in balls) {
    frame = frame.addBall(ball);
  }
  return frame;
}

void main() {
  group('Frame', () {
    test('a strike ends the frame', () {
      final frame = _play([10]);
      expect(frame.isStrike, isTrue);
      expect(frame.isSpare, isFalse);
      expect(frame.isDone, isTrue);
      expect(frame.marks, ['X']);
    });

    test('all pins with the second ball is a spare', () {
      final frame = _play([0, 10]);
      expect(frame.isStrike, isFalse);
      expect(frame.isSpare, isTrue);
      expect(frame.isDone, isTrue);
      expect(frame.marks, ['-', '/']);
    });

    test('an open frame ends after two balls', () {
      final first = _play([7]);
      expect(first.isDone, isFalse);
      expect(first.standingPins, 3);
      final frame = first.addBall(2);
      expect(frame.isDone, isTrue);
      expect(frame.marks, ['7', '2']);
    });

    test('the last frame gives bonus balls after a strike', () {
      final frame = _play([10, 10], last: true);
      expect(frame.isDone, isFalse);
      expect(frame.standingPins, 10);
      final done = frame.addBall(10);
      expect(done.isDone, isTrue);
      expect(done.marks, ['X', 'X', 'X']);
    });

    test('the last frame resets the pins after a spare', () {
      final frame = _play([9, 1], last: true);
      expect(frame.isDone, isFalse);
      expect(frame.standingPins, 10);
      expect(frame.addBall(10).marks, ['9', '/', 'X']);
    });

    test('the last frame after a strike counts the next two balls', () {
      final frame = _play([10, 3], last: true);
      expect(frame.standingPins, 7);
      expect(frame.addBall(7).marks, ['X', '3', '/']);
    });

    test('the last frame ends after two balls without a mark', () {
      expect(_play([3, 4], last: true).isDone, isTrue);
    });

    test('with 1 pin, a hit is a strike and a miss then a hit a spare', () {
      expect(_play([1], pins: 1).marks, ['X']);
      expect(_play([0, 1], pins: 1).marks, ['-', '/']);
      expect(_play([0, 0], pins: 1).marks, ['-', '-']);
    });

    test('rejects more pins than stand, negative pins and extra balls', () {
      expect(() => _play([7]).addBall(4), throwsArgumentError);
      expect(() => _play([]).addBall(-1), throwsArgumentError);
      expect(() => _play([10]).addBall(0), throwsStateError);
      expect(() => _play([1, 2], last: true).addBall(0), throwsStateError);
    });
  });
}
