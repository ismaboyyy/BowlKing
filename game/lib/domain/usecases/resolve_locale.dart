import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';

const Language fallbackLanguage = Language.en;

class ResolveLocale {
  const ResolveLocale({
    required this._localeRepository,
    required this._deviceLocaleRepository,
  });

  final LocaleRepository _localeRepository;
  final DeviceLocaleRepository _deviceLocaleRepository;

  Future<Language> call() async =>
      await _localeRepository.readLanguage() ??
      _deviceLocaleRepository.readDeviceLanguage() ??
      fallbackLanguage;
}
