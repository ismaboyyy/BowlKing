import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/audio_state.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/audio_repository.dart';

class FakeAudioRepository implements AudioRepository {
  bool fail = false;
  final List<String> calls = [];

  Future<void> _record(String call) async {
    calls.add(call);
    if (fail) throw StateError('No audio');
  }

  @override
  Future<void> play(Sound sound) => _record('play ${sound.name}');

  @override
  Future<void> stop(Sound sound) => _record('stop ${sound.name}');

  @override
  Future<void> startMusic() => _record('startMusic');

  @override
  Future<void> pauseMusic() => _record('pauseMusic');

  @override
  Future<void> resumeMusic() => _record('resumeMusic');
}

void main() {
  late FakeAudioRepository repository;
  setUp(() => repository = FakeAudioRepository());

  test('starts before the jingle', () {
    expect(AudioCubit(repository).state, const AudioIdle());
  });

  blocTest<AudioCubit, AudioState>(
    'plays the jingle, then the music',
    build: () => AudioCubit(repository),
    act: (cubit) => cubit.start(),
    expect: () => [const AudioJingle(), const AudioMusic()],
    verify: (_) => expect(repository.calls, ['play splash', 'startMusic']),
  );

  blocTest<AudioCubit, AudioState>(
    'still starts the music when the jingle fails',
    build: () {
      repository.fail = true;
      return AudioCubit(repository);
    },
    act: (cubit) => cubit.start(),
    expect: () => [const AudioJingle(), const AudioMusic()],
  );

  blocTest<AudioCubit, AudioState>(
    'forwards sounds and the music controls',
    build: () => AudioCubit(repository),
    act: (cubit) async {
      await cubit.play(Sound.chipSelect);
      await cubit.stop(Sound.ballRoll);
      await cubit.pauseMusic();
      await cubit.resumeMusic();
    },
    expect: () => <AudioState>[],
    verify: (_) => expect(repository.calls, [
      'play chipSelect',
      'stop ballRoll',
      'pauseMusic',
      'resumeMusic',
    ]),
  );

  test('never throws when the audio fails', () async {
    repository.fail = true;
    final cubit = AudioCubit(repository);
    await expectLater(cubit.play(Sound.buttonTap), completes);
    await expectLater(cubit.stop(Sound.ballRoll), completes);
    await expectLater(cubit.pauseMusic(), completes);
    await expectLater(cubit.resumeMusic(), completes);
    await cubit.close();
  });

  test('emits nothing once closed', () async {
    final cubit = AudioCubit(repository);
    await cubit.close();
    await expectLater(cubit.start(), completes);
    expect(cubit.state, const AudioIdle());
  });
}
