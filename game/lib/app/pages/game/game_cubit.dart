import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/game_settings.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit(GameSettings settings) : super(GameState(settings));

  void selectWeight(BallWeight weight) => emit(state.copyWith(weight: weight));

  void throwBall() => emit(state.copyWith(view: GameView.swing));
}
