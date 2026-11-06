import 'package:equatable/equatable.dart';

class Frame extends Equatable {
  const Frame({
    required this.pinCount,
    required this.isLast,
    this.balls = const [],
  });

  final int pinCount;

  /// The last frame gives bonus balls after a strike or a spare.
  final bool isLast;

  /// Pins down with each ball.
  final List<int> balls;

  bool get isStrike => balls.isNotEmpty && balls.first == pinCount;

  bool get isSpare =>
      !isStrike && balls.length >= 2 && balls[0] + balls[1] == pinCount;

  bool get isDone => isLast
      ? balls.length == 3 || (balls.length == 2 && !isStrike && !isSpare)
      : isStrike || balls.length == 2;

  /// The last frame sets the pins up again after a strike or a spare.
  int get standingPins {
    var standing = pinCount;
    for (final pins in balls) {
      standing -= pins;
      if (standing == 0) standing = pinCount;
    }
    return standing;
  }

  /// `X` for a strike, `/` for a spare, `-` for no pin down, else the pins.
  List<String> get marks {
    final marks = <String>[];
    var standing = pinCount;
    var fullRack = true;
    for (final pins in balls) {
      if (pins == standing) {
        marks.add(fullRack ? 'X' : '/');
      } else {
        marks.add(pins == 0 ? '-' : '$pins');
      }
      standing -= pins;
      fullRack = standing == 0;
      if (fullRack) standing = pinCount;
    }
    return marks;
  }

  /// Throws a [StateError] once the frame is done, and an [ArgumentError]
  /// when [pins] is negative or more than [standingPins].
  Frame addBall(int pins) {
    if (isDone) throw StateError('The frame is done');
    if (pins < 0 || pins > standingPins) {
      throw ArgumentError.value(pins, 'pins');
    }
    return Frame(pinCount: pinCount, isLast: isLast, balls: [...balls, pins]);
  }

  @override
  List<Object> get props => [pinCount, isLast, balls];
}
