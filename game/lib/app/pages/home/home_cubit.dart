import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/repositories/high_score_repository.dart';

const Duration _recordTimeout = Duration(milliseconds: 3_000);

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(HomeState());

  final HighScoreRepository _repository;

  Future<void> loadHighScore() async {
    var score = 0;
    try {
      score = await _repository.readHighScore().timeout(_recordTimeout);
    } catch (_) {
      // A missing record must not block a new game.
    }
    if (!isClosed) emit(state.copyWith(highScore: score, loading: false));
  }

  void toggleLaneGuides() => emit(
    state.copyWith(
      settings: state.settings.copyWith(laneGuides: !state.settings.laneGuides),
    ),
  );

  void selectPins(int count) {
    if (!pinCounts.contains(count)) return;
    emit(state.copyWith(settings: state.settings.copyWith(pinCount: count)));
  }

  void selectFrames(int count) {
    if (count < minFrameCount || count > maxFrameCount) return;
    emit(state.copyWith(settings: state.settings.copyWith(frameCount: count)));
  }

  void startGame() {
    if (!state.loading) emit(state.copyWith(gameStarted: true));
  }

  void returnHome() => emit(state.copyWith(gameStarted: false));
}
