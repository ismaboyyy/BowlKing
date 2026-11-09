import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/domain/repositories/lane_guides_repository.dart';

class LaneGuidesRepositoryImpl implements LaneGuidesRepository {
  const LaneGuidesRepositoryImpl(this._dataSource);

  final PreferencesDataSource _dataSource;

  @override
  Future<bool?> readLaneGuides() => _dataSource.readLaneGuides();

  @override
  Future<void> saveLaneGuides(bool on) => _dataSource.writeLaneGuides(on);
}
