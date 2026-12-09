import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/game_over/game_over_state.dart';
import 'package:game/domain/usecases/save_high_score.dart';

class GameOverCubit extends Cubit<GameOverState> {
  GameOverCubit(this._saveHighScore) : super(const GameOverState());

  final SaveHighScore _saveHighScore;
  Future<void>? _saving;

  Future<void> saveScore(int score) => _saving ??= _save(score);

  Future<void> _save(int score) async {
    var newHighScore = false;
    try {
      newHighScore = await _saveHighScore(score);
    } on Exception {
      // A storage failure must not hide the final score.
    }
    if (!isClosed) {
      emit(GameOverState(saving: false, newHighScore: newHighScore));
    }
  }

  void home() => _leave(GameOverDestination.home);

  void playAgain() => _leave(GameOverDestination.playAgain);

  void _leave(GameOverDestination destination) {
    if (isClosed || state.saving || state.destination != null) return;
    emit(
      GameOverState(
        saving: false,
        newHighScore: state.newHighScore,
        destination: destination,
      ),
    );
  }
}
