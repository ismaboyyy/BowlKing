import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/domain/entities/game_settings.dart';

import 'package:game/domain/repositories/high_score_repository.dart';

class FakeHighScoreRepository implements HighScoreRepository {
  int score = 0;
  bool fail = false;
  Completer<int>? pending;

  @override
  Future<int> readHighScore() async {
    if (fail) throw StateError('Storage unavailable');
    return pending?.future ?? score;
  }

  @override
  Future<void> saveHighScore(int score) async {
    if (score > this.score) this.score = score;
  }
}

void main() {
  late FakeHighScoreRepository repository;
  setUp(() => repository = FakeHighScoreRepository());

  blocTest<HomeCubit, HomeState>(
    'loads the saved record',
    build: () => HomeCubit(repository..score = 128),
    act: (cubit) => cubit.loadHighScore(),
    expect: () => [HomeState(highScore: 128, loading: false)],
  );

  blocTest<HomeCubit, HomeState>(
    'a failed record read still allows starting',
    build: () => HomeCubit(repository..fail = true),
    act: (cubit) async {
      await cubit.loadHighScore();
      cubit.startGame();
    },
    expect: () => [
      HomeState(loading: false),
      HomeState(loading: false, gameStarted: true),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'keeps settings when the record finishes loading',
    build: () {
      repository.pending = Completer<int>();
      return HomeCubit(repository);
    },
    act: (cubit) async {
      final loading = cubit.loadHighScore();
      cubit.toggleLaneGuides();
      cubit.selectPins(3);
      cubit.selectFrames(1);
      repository.pending!.complete(90);
      await loading;
    },
    verify: (cubit) {
      expect(
        cubit.state.settings,
        GameSettings(laneGuides: false, pinCount: 3, frameCount: 1),
      );
      expect(cubit.state.highScore, 90);
    },
  );

  blocTest<HomeCubit, HomeState>(
    'ignores invalid settings and starting while loading',
    build: () => HomeCubit(repository),
    act: (cubit) {
      cubit.selectPins(2);
      cubit.selectFrames(0);
      cubit.selectFrames(11);
      cubit.startGame();
    },
    expect: () => <HomeState>[],
  );

  test('closing during a read does not emit', () async {
    repository.pending = Completer<int>();
    final cubit = HomeCubit(repository);
    final loading = cubit.loadHighScore();
    await cubit.close();
    repository.pending!.complete(128);
    await loading;
    expect(cubit.state.loading, isTrue);
  });
}
