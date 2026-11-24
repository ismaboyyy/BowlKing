import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_state.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/audio_repository.dart';

/// Plays every sound and the music. A failing sound never stops the game: it
/// just stays silent.
class AudioCubit extends Cubit<AudioState> {
  AudioCubit(this._repository) : super(const AudioIdle());

  final AudioRepository _repository;

  Future<void> start() async {
    if (isClosed) return;
    emit(const AudioJingle());
    await _silently(() => _repository.play(Sound.splash));
    if (isClosed) return;
    emit(const AudioMusic());
    await _silently(_repository.startMusic);
  }

  Future<void> play(Sound sound) => _silently(() => _repository.play(sound));

  Future<void> stop(Sound sound) => _silently(() => _repository.stop(sound));

  Future<void> pauseMusic() => _silently(_repository.pauseMusic);

  Future<void> resumeMusic() => _silently(_repository.resumeMusic);

  Future<void> _silently(Future<void> Function() action) async {
    try {
      await action();
    } on Exception {
      // The game goes on in silence.
    }
  }
}
