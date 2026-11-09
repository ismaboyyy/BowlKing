import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/domain/entities/game_settings.dart';

import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/lane_guides_repository.dart';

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

class FakeLaneGuidesRepository implements LaneGuidesRepository {
  bool? laneGuides;
  bool fail = false;

  @override
  Future<bool?> readLaneGuides() async {
    if (fail) throw StateError('Storage unavailable');
    return laneGuides;
  }

  @override
  Future<void> saveLaneGuides(bool on) async {
    if (fail) throw StateError('Storage unavailable');
    laneGuides = on;
  }
}

void main() {
  late FakeHighScoreRepository repository;
  late FakeLaneGuidesRepository laneGuides;
  setUp(() {
    repository = FakeHighScoreRepository();
    laneGuides = FakeLaneGuidesRepository();
  });

  HomeCubit buildCubit() => HomeCubit(repository, laneGuides);

  blocTest<HomeCubit, HomeState>(
    'loads the saved record',
    build: () {
      repository.score = 128;
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [HomeState(highScore: 128, loading: false)],
  );

  blocTest<HomeCubit, HomeState>(
    'loads the saved lane guides',
    build: () {
      laneGuides.laneGuides = false;
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      HomeState(settings: GameSettings(laneGuides: false), loading: false),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'keeps lane guides on when none are saved or reading fails',
    build: () {
      laneGuides.fail = true;
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [HomeState(loading: false)],
  );

  blocTest<HomeCubit, HomeState>(
    'saves the lane guides when toggled',
    build: buildCubit,
    act: (cubit) => cubit
      ..toggleLaneGuides()
      ..toggleLaneGuides()
      ..toggleLaneGuides(),
    verify: (_) => expect(laneGuides.laneGuides, isFalse),
  );

  blocTest<HomeCubit, HomeState>(
    'toggles even when saving fails',
    build: () {
      laneGuides.fail = true;
      return buildCubit();
    },
    act: (cubit) => cubit.toggleLaneGuides(),
    expect: () => [HomeState(settings: GameSettings(laneGuides: false))],
  );

  blocTest<HomeCubit, HomeState>(
    'a failed record read still allows starting',
    build: () {
      repository.fail = true;
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.load();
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
      return buildCubit();
    },
    act: (cubit) async {
      final loading = cubit.load();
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
    build: buildCubit,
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
    final cubit = buildCubit();
    final loading = cubit.load();
    await cubit.close();
    repository.pending!.complete(128);
    await loading;
    expect(cubit.state.loading, isTrue);
  });
}
