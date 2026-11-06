import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/scorecard.dart';

enum GameView { throwSetup, swing }

class GameState extends Equatable {
  GameState(
    this.settings, {
    Scorecard? scorecard,
    this.weight = BallWeight.medium,
    this.view = GameView.throwSetup,
  }) : scorecard = scorecard ?? Scorecard(settings);

  final GameSettings settings;
  final Scorecard scorecard;
  final BallWeight weight;
  final GameView view;

  GameState copyWith({
    Scorecard? scorecard,
    BallWeight? weight,
    GameView? view,
  }) => GameState(
    settings,
    scorecard: scorecard ?? this.scorecard,
    weight: weight ?? this.weight,
    view: view ?? this.view,
  );

  @override
  List<Object> get props => [settings, scorecard, weight, view];
}
