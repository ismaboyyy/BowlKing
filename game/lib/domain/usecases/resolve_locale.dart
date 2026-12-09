import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';

const Duration _localeTimeout = Duration(milliseconds: 3_000);

class ResolveLocale {
  const ResolveLocale(this._localeRepository, this._deviceLocaleRepository);

  final LocaleRepository _localeRepository;
  final DeviceLocaleRepository _deviceLocaleRepository;

  Future<Language> call() async {
    try {
      final saved = await _localeRepository.readLanguage().timeout(
        _localeTimeout,
      );
      if (saved != null) return saved;
    } on Exception {
      // A storage failure must not prevent choosing the phone's language.
    }
    try {
      return _deviceLocaleRepository.readDeviceLanguage() ?? Language.en;
    } on Exception {
      return Language.en;
    }
  }
}
