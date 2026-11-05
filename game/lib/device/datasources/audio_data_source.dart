import 'package:audioplayers/audioplayers.dart';

/// Longer than any sound effect, so a sound that never reports its end still
/// lets the caller go on.
const Duration _maxSoundLength = Duration(milliseconds: 10_000);

class AudioDataSource {
  final Map<String, AudioPlayer> _players = {};
  final AudioPlayer _loop = AudioPlayer();
  Future<void>? _context;

  // Ambient on iOS: the silent switch mutes the game and sounds mix together.
  Future<void> _ready() => _context ??= AudioPlayer.global.setAudioContext(
    AudioContextConfig(respectSilence: true).build(),
  );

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
    await _loop.setReleaseMode(ReleaseMode.loop);
    await _loop.play(AssetSource(path), volume: volume);
  }

  Future<void> pauseLoop() => _loop.pause();

  Future<void> resumeLoop() => _loop.resume();
}
