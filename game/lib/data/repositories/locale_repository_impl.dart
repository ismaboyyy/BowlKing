import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/locale_repository.dart';

class LocaleRepositoryImpl implements LocaleRepository {
  const LocaleRepositoryImpl(this._dataSource);

  final PreferencesDataSource _dataSource;

  @override
  Future<Language?> readLanguage() async {
    final saved = await _dataSource.readLocale();
    for (final language in Language.values) {
      if (language.name == saved) return language;
    }
    return null;
  }

  @override
  Future<void> saveLanguage(Language language) =>
      _dataSource.writeLocale(language.name);
}
