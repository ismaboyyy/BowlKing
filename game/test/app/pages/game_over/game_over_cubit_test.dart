import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/game_over/game_over_cubit.dart';
import 'package:game/app/pages/game_over/game_over_state.dart';
import 'package:game/domain/usecases/save_high_score.dart';

import 'package:game/domain/repositories/high_score_repository.dart';

class _FakeHighScoreRepository implements HighScoreRepository {
  int score = 100;
  int writes = 0;
  bool fails = false;
  Completer<int>? pending;

  @override
  Future<int> readHighScore() async {
    if (fails) throw StateError('Storage unavailable');
    return pending?.future ?? score;
  }

  @override
  Future<void> saveHighScore(int score) async {
    this.score = score;
    writes++;
  }
}

void main() {
  late _FakeHighScoreRepository repository;
  setUp(() => repository = _FakeHighScoreRepository());

  GameOverCubit buildCubit() => GameOverCubit(SaveHighScore(repository));

  blocTest<GameOverCubit, GameOverState>(
    'shows a saved new record',
    build: buildCubit,
    act: (cubit) => cubit.saveScore(142),
    expect: () => [const GameOverState(saving: false, newHighScore: true)],
    verify: (_) => expect(repository.score, 142),
  );

  blocTest<GameOverCubit, GameOverState>(
    'still shows Game over when storage fails',
    build: () => buildCubit(),
    setUp: () => repository.fails = true,
    act: (cubit) => cubit.saveScore(142),
    expect: () => [const GameOverState(saving: false)],
  );

  blocTest<GameOverCubit, GameOverState>(
    'forwards Home only once after saving',
    build: buildCubit,
    act: (cubit) async {
      cubit.home();
      await cubit.saveScore(80);
      cubit.home();
      cubit.playAgain();
    },
    expect: () => [
      const GameOverState(saving: false),
      const GameOverState(saving: false, destination: GameOverDestination.home),
    ],
  );

  blocTest<GameOverCubit, GameOverState>(
    'forwards Play again',
    build: buildCubit,
    act: (cubit) async {
      await cubit.saveScore(80);
      cubit.playAgain();
    },
    expect: () => [
      const GameOverState(saving: false),
      const GameOverState(
        saving: false,
        destination: GameOverDestination.playAgain,
      ),
    ],
  );

  test('saves once even when requested twice', () async {
    final cubit = buildCubit();
    await Future.wait([cubit.saveScore(142), cubit.saveScore(142)]);
    expect(repository.writes, 1);
    await cubit.close();
  });

  test('does not emit after closing during a save', () async {
    repository.pending = Completer<int>();
    final cubit = buildCubit();
    final saving = cubit.saveScore(142);
    await cubit.close();
    repository.pending!.complete(100);
    await saving;
    expect(cubit.state, const GameOverState());
  });
}
