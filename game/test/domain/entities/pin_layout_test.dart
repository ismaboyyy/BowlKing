import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/pin_layout.dart';

List<int> _numbersOf(int pinCount) =>
    PinLayout(pinCount).spots.map((spot) => spot.number).toList();

PinSpot _spot(int pinCount, int number) =>
    PinLayout(pinCount).spots.firstWhere((spot) => spot.number == number);

void main() {
  group('PinLayout', () {
    test('has one spot per pin, numbered from 1', () {
      for (final pinCount in pinCounts) {
        expect(_numbersOf(pinCount), [for (var i = 1; i <= pinCount; i++) i]);
      }
    });

    test('puts the head pin on the same spot in every layout', () {
      for (final pinCount in pinCounts) {
        expect(_spot(pinCount, 1), const PinSpot(number: 1, row: 0, x: 0));
      }
    });

    test('makes each smaller layout the front of the 10 pins', () {
      final ten = PinLayout(10).spots;
      expect(PinLayout(1).spots, ten.sublist(0, 1));
      expect(PinLayout(3).spots, ten.sublist(0, 3));
      expect(PinLayout(7).spots.sublist(0, 6), ten.sublist(0, 6));
    });

    test('puts the 7th pin of 7 centered behind pin 5', () {
      final five = _spot(7, 5);
      final seven = _spot(7, 7);

      expect(seven.x, five.x);
      expect(seven.row, five.row + 1);
    });

    test('puts the back row of 10 pins one spacing apart', () {
      expect(
        [
          for (final number in [7, 8, 9, 10]) _spot(10, number).x,
        ],
        [-1.5, -0.5, 0.5, 1.5],
      );
    });

    test('rejects an unsupported pin count', () {
      expect(() => PinLayout(5), throwsArgumentError);
      expect(() => PinLayout(0), throwsArgumentError);
    });
  });
}
