import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';

class DeviceLocaleRepositoryImpl implements DeviceLocaleRepository {
  const DeviceLocaleRepositoryImpl(this._systemLocale);

  final SystemLocaleDataSource _systemLocale;

  @override
  Language? readDeviceLanguage() =>
      Language.values.asNameMap()[_systemLocale.readLanguageCode()];
}
