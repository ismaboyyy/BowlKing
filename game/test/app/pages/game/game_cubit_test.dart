import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/scorecard.dart';

void main() {
  final settings = GameSettings(pinCount: 7, frameCount: 2, laneGuides: false);

  test('starts on Throw setup with the settings and a medium ball', () {
    final state = GameCubit(settings).state;
    expect(state.settings, settings);
    expect(state.scorecard, Scorecard(settings));
    expect(state.weight, BallWeight.medium);
    expect(state.view, GameView.throwSetup);
  });

  blocTest<GameCubit, GameState>(
    'selects a ball weight',
    build: () => GameCubit(settings),
    act: (cubit) => cubit.selectWeight(BallWeight.heavy),
    expect: () => [GameState(settings, weight: BallWeight.heavy)],
  );

  blocTest<GameCubit, GameState>(
    'throws with the selected weight',
    build: () => GameCubit(settings),
    act: (cubit) => cubit
      ..selectWeight(BallWeight.light)
      ..throwBall(),
    expect: () => [
      GameState(settings, weight: BallWeight.light),
      GameState(settings, weight: BallWeight.light, view: GameView.swing),
    ],
  );
}
