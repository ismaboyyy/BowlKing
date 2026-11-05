import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/game_settings.dart';

class HomeState extends Equatable {
  HomeState({
    GameSettings? settings,
    this.highScore = 0,
    this.loading = true,
    this.gameStarted = false,
  }) : settings = settings ?? GameSettings();

  final GameSettings settings;
  final int highScore;
  final bool loading;
  final bool gameStarted;

  HomeState copyWith({
    GameSettings? settings,
    int? highScore,
    bool? loading,
    bool? gameStarted,
  }) => HomeState(
    settings: settings ?? this.settings,
    highScore: highScore ?? this.highScore,
    loading: loading ?? this.loading,
    gameStarted: gameStarted ?? this.gameStarted,
  );

  @override
  List<Object> get props => [settings, highScore, loading, gameStarted];
}
