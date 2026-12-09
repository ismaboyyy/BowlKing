import 'package:game/device/datasources/audio_data_source.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/audio_repository.dart';

/// Paths under `assets/`, as listed in `docs/gameplay.md`.
const Map<Sound, String> soundFiles = {
  Sound.splash: 'sfx/splash-jingle.mp3',
  Sound.throwRelease: 'sfx/throw-release.mp3',
  Sound.ballRoll: 'sfx/ball-roll.mp3',
  Sound.pinHit: 'sfx/pin-hit.mp3',
  Sound.strike: 'sfx/strike.mp3',
  Sound.spare: 'sfx/spare.mp3',
  Sound.noPins: 'sfx/no-pins.mp3',
  Sound.throwNotDetected: 'sfx/throw-not-detected.mp3',
  Sound.noMotionSensor: 'sfx/no-motion-sensor.mp3',
  Sound.gameOver: 'sfx/game-over.mp3',
  Sound.newHighScore: 'sfx/new-high-score.mp3',
  Sound.buttonTap: 'sfx/button-tap.mp3',
  Sound.chipSelect: 'sfx/chip-select.mp3',
  Sound.swingStart: 'sfx/swing-start.mp3',
  Sound.swingCancel: 'sfx/swing-cancel.mp3',
};

const String musicFile = 'music/background.mp3';

/// From 0 (silent) to 1 (full volume).
const double soundVolume = 0.4;
const double musicVolume = 1;

class AudioRepositoryImpl implements AudioRepository {
  const AudioRepositoryImpl(this._dataSource);

  final AudioDataSource _dataSource;

  @override
  Future<void> play(Sound sound) =>
      _dataSource.play(soundFiles[sound]!, soundVolume);

  @override
  Future<void> stop(Sound sound) => _dataSource.stop(soundFiles[sound]!);

  @override
  Future<void> startMusic() => _dataSource.loop(musicFile, musicVolume);

  @override
  Future<void> pauseMusic() => _dataSource.pauseLoop();

  @override
  Future<void> resumeMusic() => _dataSource.resumeLoop();
}
