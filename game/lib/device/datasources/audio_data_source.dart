import 'package:audioplayers/audioplayers.dart';

/// Longer than any sound effect, so a sound that never reports its end still
/// lets the caller go on.
const Duration _maxSoundLength = Duration(milliseconds: 10_000);

/// Ambient on iOS: the silent switch mutes the game and sounds mix together.
/// Android gets its own type, since the silent option there makes sounds
/// ringtones, which play on the speaker even with headphones in.
AudioContext buildAudioContext({bool music = false}) =>
    AudioContextConfig(respectSilence: true).build().copy(
      android: AudioContextAndroid(
        usageType: AndroidUsageType.game,
        audioFocus: music ? AndroidAudioFocus.gain : AndroidAudioFocus.none,
      ),
    );

class AudioDataSource {
  final Map<String, AudioPlayer> _players = {};
  final AudioPlayer _loop = AudioPlayer();
  Future<void>? _context;

  Future<void> _ready() =>
      _context ??= AudioPlayer.global.setAudioContext(buildAudioContext());

  /// Completes when the sound has finished, or after [_maxSoundLength].
  Future<void> play(String path, double volume) async {
    await _ready();
    final player = _players.putIfAbsent(path, AudioPlayer.new);
    final finished = player.onPlayerComplete.timeout(_maxSoundLength).first;
    await player.stop();
    await player.play(AssetSource(path), volume: volume);
    await finished;
  }

  Future<void> stop(String path) async => _players[path]?.stop();

  Future<void> loop(String path, double volume) async {
    await _ready();
    await _loop.setAudioContext(buildAudioContext(music: true));
    await _loop.setReleaseMode(ReleaseMode.loop);
    await _loop.play(AssetSource(path), volume: volume);
  }

  Future<void> pauseLoop() => _loop.pause();

  Future<void> resumeLoop() => _loop.resume();
}
