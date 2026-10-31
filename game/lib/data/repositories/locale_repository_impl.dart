import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/locale_repository.dart';

const String localeKey = 'locale';

class LocaleRepositoryImpl implements LocaleRepository {
  const LocaleRepositoryImpl(this._preferences);

  final PreferencesDataSource _preferences;

  @override
  Future<Language?> readLanguage() async {
    try {
      final code = await _preferences.readString(localeKey);
      return Language.values.asNameMap()[code];
    } on Exception {
      return null;
    }
  }
}
