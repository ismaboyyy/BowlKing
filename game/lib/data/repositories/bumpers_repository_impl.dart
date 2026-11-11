import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/domain/repositories/bumpers_repository.dart';

class BumpersRepositoryImpl implements BumpersRepository {
  const BumpersRepositoryImpl(this._dataSource);

  final PreferencesDataSource _dataSource;

  @override
  Future<bool?> readBumpers() => _dataSource.readBumpers();

  @override
  Future<void> saveBumpers(bool on) => _dataSource.writeBumpers(on);
}
