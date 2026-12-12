import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/bumpers_repository.dart';

const Duration _recordTimeout = Duration(milliseconds: 3_000);

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository, this._bumpersRepository) : super(HomeState());

  final HighScoreRepository _repository;
  final BumpersRepository _bumpersRepository;

  Future<void> load() async {
    final (score, bumpers) = await (_readHighScore(), _readBumpers()).wait;
    if (isClosed) return;
    emit(
      state.copyWith(
        highScore: score,
        loading: false,
        settings: bumpers == null
            ? null
            : state.settings.copyWith(bumpers: bumpers),
      ),
    );
  }

  Future<int> _readHighScore() async {
    try {
      return await _repository.readHighScore().timeout(_recordTimeout);
    } on Exception {
      // A missing record must not block a new game.
      return 0;
    }
  }

  Future<bool?> _readBumpers() async {
    try {
      return await _bumpersRepository.readBumpers().timeout(_recordTimeout);
    } on Exception {
      // An unreadable choice falls back to the default.
      return null;
    }
  }

  void toggleBumpers() {
    final bumpers = !state.settings.bumpers;
    emit(state.copyWith(settings: state.settings.copyWith(bumpers: bumpers)));
    _bumpersRepository.saveBumpers(bumpers).catchError((Object _) {
      // A failed save keeps the switch for this session only.
    }, test: (Object error) => error is Exception);
  }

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
