import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/lane_guides_repository.dart';

const Duration _recordTimeout = Duration(milliseconds: 3_000);

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository, this._laneGuidesRepository) : super(HomeState());

  final HighScoreRepository _repository;
  final LaneGuidesRepository _laneGuidesRepository;

  Future<void> load() async {
    final (score, laneGuides) = await (
      _readHighScore(),
      _readLaneGuides(),
    ).wait;
    if (isClosed) return;
    emit(
      state.copyWith(
        highScore: score,
        loading: false,
        settings: laneGuides == null
            ? null
            : state.settings.copyWith(laneGuides: laneGuides),
      ),
    );
  }

  Future<int> _readHighScore() async {
    try {
      return await _repository.readHighScore().timeout(_recordTimeout);
    } catch (_) {
      // A missing record must not block a new game.
      return 0;
    }
  }

  Future<bool?> _readLaneGuides() async {
    try {
      return await _laneGuidesRepository.readLaneGuides().timeout(
        _recordTimeout,
      );
    } catch (_) {
      // Unreadable lane guides fall back to the default.
      return null;
    }
  }

  void toggleLaneGuides() {
    final laneGuides = !state.settings.laneGuides;
    emit(
      state.copyWith(settings: state.settings.copyWith(laneGuides: laneGuides)),
    );
    _laneGuidesRepository.saveLaneGuides(laneGuides).catchError((Object _) {
      // A failed save keeps the switch for this session only.
    });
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
