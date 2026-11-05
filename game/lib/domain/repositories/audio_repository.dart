import 'package:game/domain/entities/sound.dart';

abstract interface class AudioRepository {
  /// Completes when the sound has finished playing.
  Future<void> play(Sound sound);

  Future<void> stop(Sound sound);

  /// Loops until paused.
  Future<void> startMusic();

  Future<void> pauseMusic();

  Future<void> resumeMusic();
}
