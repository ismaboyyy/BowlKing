import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/pin_layout.dart';

const int minFrameCount = 1;
const int maxFrameCount = 10;

class GameSettings extends Equatable {
  GameSettings({
    this.laneGuides = true,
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

  // TODO: keep the ball out of the gutter when on, once the throw result exists.
  final bool laneGuides;
  final int pinCount;
  final int frameCount;

  GameSettings copyWith({bool? laneGuides, int? pinCount, int? frameCount}) =>
      GameSettings(
        laneGuides: laneGuides ?? this.laneGuides,
        pinCount: pinCount ?? this.pinCount,
        frameCount: frameCount ?? this.frameCount,
      );

  @override
  List<Object> get props => [laneGuides, pinCount, frameCount];
}
