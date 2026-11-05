import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/audio_data_source.dart';
import 'package:game/device/repositories/audio_repository_impl.dart';
import 'package:game/domain/entities/sound.dart';

class _FakeAudioDataSource implements AudioDataSource {
  final List<String> calls = [];

  @override
  Future<void> play(String path) async => calls.add('play $path');

  @override
  Future<void> stop(String path) async => calls.add('stop $path');

  @override
  Future<void> loop(String path) async => calls.add('loop $path');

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

    test('plays and stops a sound by its file', () async {
      final dataSource = _FakeAudioDataSource();
      final repository = AudioRepositoryImpl(dataSource);

      await repository.play(Sound.splash);
      await repository.stop(Sound.ballRoll);

      expect(dataSource.calls, [
        'play sfx/splash-jingle.mp3',
        'stop sfx/ball-roll.mp3',
      ]);
    });

    test('loops, pauses and resumes the music', () async {
      final dataSource = _FakeAudioDataSource();
      final repository = AudioRepositoryImpl(dataSource);

      await repository.startMusic();
      await repository.pauseMusic();
      await repository.resumeMusic();

      expect(dataSource.calls, [
        'loop music/background.mp3',
        'pauseLoop',
        'resumeLoop',
      ]);
    });
  });
}
