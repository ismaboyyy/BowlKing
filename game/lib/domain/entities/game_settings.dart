import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/pin_layout.dart';

const int minFrameCount = 1;
const int maxFrameCount = 10;

class GameSettings extends Equatable {
  GameSettings({this.pinCount = 10, this.frameCount = maxFrameCount}) {
    if (!pinCounts.contains(pinCount)) {
      throw ArgumentError.value(pinCount, 'pinCount');
    }
    if (frameCount < minFrameCount || frameCount > maxFrameCount) {
      throw ArgumentError.value(frameCount, 'frameCount');
    }
  }

  final int pinCount;
  final int frameCount;

  GameSettings copyWith({int? pinCount, int? frameCount}) => GameSettings(
    pinCount: pinCount ?? this.pinCount,
    frameCount: frameCount ?? this.frameCount,
  );

  @override
  List<Object> get props => [pinCount, frameCount];
}
