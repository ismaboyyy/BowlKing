import 'package:equatable/equatable.dart';

enum GameOverDestination { home, playAgain }

class GameOverState extends Equatable {
  const GameOverState({
    this.saving = true,
    this.newHighScore = false,
    this.destination,
  });

  final bool saving;
  final bool newHighScore;
  final GameOverDestination? destination;

  @override
  List<Object?> get props => [saving, newHighScore, destination];
}
