import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/device/repositories/device_locale_repository_impl.dart';
import 'package:game/domain/entities/language.dart';

class _LocaleSource implements SystemLocaleDataSource {
  _LocaleSource(this.code);
  final String code;

  @override
  String readLanguageCode() => code;
}

void main() {
  for (final language in Language.values) {
    test('recognizes ${language.name}', () {
      expect(
        DeviceLocaleRepositoryImpl(_LocaleSource(language.name))
            .readDeviceLanguage(),
        language,
      );
    });
  }

  test('unsupported device language has no domain match', () {
    expect(
      DeviceLocaleRepositoryImpl(_LocaleSource('de')).readDeviceLanguage(),
      isNull,
    );
  });
}
