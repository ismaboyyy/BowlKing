import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/audio_data_source.dart';
import 'package:game/device/repositories/audio_repository_impl.dart';
import 'package:game/domain/entities/sound.dart';

class _FakeAudioDataSource implements AudioDataSource {
  final List<String> calls = [];

  @override
  Future<void> play(String path, double volume) async =>
      calls.add('play $path $volume');

  @override
  Future<void> stop(String path) async => calls.add('stop $path');

  @override
  Future<void> loop(String path, double volume) async =>
      calls.add('loop $path $volume');

  @override
  Future<void> pauseLoop() async => calls.add('pauseLoop');

  @override
  Future<void> resumeLoop() async => calls.add('resumeLoop');
}

void main() {
  group('AudioRepositoryImpl', () {
    test('every sound has a file in assets', () {
      for (final sound in Sound.values) {
        final path = soundFiles[sound];
        expect(path, isNotNull, reason: sound.name);
        expect(File('assets/$path').existsSync(), isTrue, reason: path);
      }
      expect(File('assets/$musicFile').existsSync(), isTrue);
    });

    test('volumes are between 0 and 1', () {
      expect(soundVolume, inInclusiveRange(0, 1));
      expect(musicVolume, inInclusiveRange(0, 1));
    });

    test('plays a sound at the sound volume and stops it', () async {
      final dataSource = _FakeAudioDataSource();
      final repository = AudioRepositoryImpl(dataSource);

      await repository.play(Sound.splash);
      await repository.stop(Sound.ballRoll);

      expect(dataSource.calls, [
        'play sfx/splash-jingle.mp3 $soundVolume',
        'stop sfx/ball-roll.mp3',
      ]);
    });

    test('loops the music at the music volume, pauses and resumes', () async {
      final dataSource = _FakeAudioDataSource();
      final repository = AudioRepositoryImpl(dataSource);

      await repository.startMusic();
      await repository.pauseMusic();
      await repository.resumeMusic();

      expect(dataSource.calls, [
        'loop music/background.mp3 $musicVolume',
        'pauseLoop',
        'resumeLoop',
      ]);
    });
  });
}
