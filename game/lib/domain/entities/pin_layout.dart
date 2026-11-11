import 'package:equatable/equatable.dart';

const List<int> pinCounts = [1, 3, 7, 10];

const double laneWidthInPinSpacings = 4.0;

class PinLayout extends Equatable {
  /// Throws an [ArgumentError] unless [pinCount] is in [pinCounts].
  PinLayout(this.pinCount) {
    if (!pinCounts.contains(pinCount)) {
      throw ArgumentError.value(pinCount, 'pinCount');
    }
  }

  final int pinCount;

  List<PinSpot> get spots => switch (pinCount) {
    1 => _front.sublist(0, 1),
    3 => _front.sublist(0, 3),
    7 => [..._front, const PinSpot(number: 7, row: 3, x: 0)],
    _ => [
      ..._front,
      const PinSpot(number: 7, row: 3, x: -1.5),
      const PinSpot(number: 8, row: 3, x: -0.5),
      const PinSpot(number: 9, row: 3, x: 0.5),
      const PinSpot(number: 10, row: 3, x: 1.5),
    ],
  };

  @override
  List<Object> get props => [pinCount];
}

class PinSpot extends Equatable {
  const PinSpot({required this.number, required this.row, required this.x});

  final int number;

  /// 0 is the head pin's row, the nearest to the player.
  final int row;

  /// Across the lane from the head pin, in pin spacings, right is positive.
  final double x;

  @override
  List<Object> get props => [number, row, x];
}

const List<PinSpot> _front = [
  PinSpot(number: 1, row: 0, x: 0),
  PinSpot(number: 2, row: 1, x: -0.5),
  PinSpot(number: 3, row: 1, x: 0.5),
  PinSpot(number: 4, row: 2, x: -1),
  PinSpot(number: 5, row: 2, x: 0),
  PinSpot(number: 6, row: 2, x: 1),
];
