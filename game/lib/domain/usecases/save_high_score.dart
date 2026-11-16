import 'package:game/domain/repositories/high_score_repository.dart';

const Duration _storageTimeout = Duration(milliseconds: 3_000);

class SaveHighScore {
  const SaveHighScore(this._repository);

  final HighScoreRepository _repository;

  Future<bool> call(int score) async {
    final previous = await _repository.readHighScore().timeout(_storageTimeout);
    if (score <= previous) return false;
    await _repository.saveHighScore(score).timeout(_storageTimeout);
    return true;
  }
}
