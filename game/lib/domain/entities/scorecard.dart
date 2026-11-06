import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/frame.dart';
import 'package:game/domain/entities/game_settings.dart';

class Scorecard extends Equatable {
  Scorecard(GameSettings settings)
    : frames = List.unmodifiable([
        for (var i = 0; i < settings.frameCount; i++)
          Frame(
            pinCount: settings.pinCount,
            isLast: i == settings.frameCount - 1,
          ),
      ]);

  const Scorecard._(this.frames);

  final List<Frame> frames;

  bool get isStarted => frames.first.balls.isNotEmpty;

  bool get isOver => frames.last.isDone;

  /// Index of the frame being played, the last one once the game is over.
  int get currentFrame {
    final index = frames.indexWhere((frame) => !frame.isDone);
    return index < 0 ? frames.length - 1 : index;
  }

  /// Only the last frame has a bonus ball.
  int get currentBall => frames[currentFrame].balls.length + 1;

  /// Null until the frame's score is final.
  List<int?> get runningTotals {
    final balls = [for (final frame in frames) ...frame.balls];
    final totals = <int?>[];
    int? total = 0;
    var start = 0;
    for (final frame in frames) {
      final counted = frame.isLast
          ? frame.balls.length
          : (frame.isStrike || frame.isSpare ? 3 : 2);
      final isFinal = frame.isDone && start + counted <= balls.length;
      total = total != null && isFinal
          ? total + balls.skip(start).take(counted).fold(0, (a, b) => a + b)
          : null;
      totals.add(total);
      start += frame.balls.length;
    }
    return totals;
  }

  /// Throws a [StateError] once the game is over. See [Frame.addBall].
  Scorecard addBall(int pins) {
    if (isOver) throw StateError('The game is over');
    final index = currentFrame;
    return Scorecard._(
      List.unmodifiable([
        for (var i = 0; i < frames.length; i++)
          i == index ? frames[i].addBall(pins) : frames[i],
      ]),
    );
  }

  @override
  List<Object> get props => [frames];
}
