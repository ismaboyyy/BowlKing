import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/device/repositories/device_locale_repository_impl.dart';
import 'package:game/domain/entities/language.dart';

class _FakeSystemLocaleDataSource implements SystemLocaleDataSource {
  _FakeSystemLocaleDataSource(this.code);

  final String code;

  @override
  String readLanguageCode() => code;
}

Language? _languageOf(String code) =>
    DeviceLocaleRepositoryImpl(_FakeSystemLocaleDataSource(code))
        .readDeviceLanguage();

void main() {
  group('DeviceLocaleRepositoryImpl', () {
    test('reads English and French', () {
      expect(_languageOf('en'), Language.en);
      expect(_languageOf('fr'), Language.fr);
    });

    test('gives null for any other language', () {
      expect(_languageOf('de'), isNull);
    });
  });
}
