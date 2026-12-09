import 'package:game/domain/entities/sound.dart';

abstract interface class AudioRepository {
  Future<void> play(Sound sound);

  Future<void> stop(Sound sound);

  /// Loops until paused.
  Future<void> startMusic();

  Future<void> pauseMusic();

  Future<void> resumeMusic();
}
