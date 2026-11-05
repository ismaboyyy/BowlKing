import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/domain/repositories/high_score_repository.dart';

class HighScoreRepositoryImpl implements HighScoreRepository {
  const HighScoreRepositoryImpl(this._dataSource);

  final PreferencesDataSource _dataSource;

  @override
  Future<int> readHighScore() async => await _dataSource.readHighScore() ?? 0;

  @override
  Future<void> saveHighScore(int score) async {
    if (score > await readHighScore()) {
      await _dataSource.writeHighScore(score);
    }
  }
}
