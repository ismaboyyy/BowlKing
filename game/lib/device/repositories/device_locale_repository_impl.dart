import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';

class DeviceLocaleRepositoryImpl implements DeviceLocaleRepository {
  const DeviceLocaleRepositoryImpl(this._dataSource);

  final SystemLocaleDataSource _dataSource;

  @override
  Language? readDeviceLanguage() {
    final code = _dataSource.readLanguageCode();
    for (final language in Language.values) {
      if (language.name == code) return language;
    }
    return null;
  }
}
