import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/pin_layout.dart';

const int minFrameCount = 1;
const int maxFrameCount = 10;

class GameSettings extends Equatable {
  GameSettings({
    this.bumpers = true,
    this.pinCount = 10,
    this.frameCount = maxFrameCount,
  }) {
    if (!pinCounts.contains(pinCount)) {
      throw ArgumentError.value(pinCount, 'pinCount');
    }
    if (frameCount < minFrameCount || frameCount > maxFrameCount) {
      throw ArgumentError.value(frameCount, 'frameCount');
    }
  }

  /// Bumpers keep the ball out of the gutters on the sides.
  final bool bumpers;
  final int pinCount;
  final int frameCount;

  GameSettings copyWith({bool? bumpers, int? pinCount, int? frameCount}) =>
      GameSettings(
        bumpers: bumpers ?? this.bumpers,
        pinCount: pinCount ?? this.pinCount,
        frameCount: frameCount ?? this.frameCount,
      );

  @override
  List<Object> get props => [bumpers, pinCount, frameCount];
}
