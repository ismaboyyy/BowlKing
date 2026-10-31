import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

class _FakeLocaleRepository implements LocaleRepository {
  _FakeLocaleRepository(this.saved);

  final Language? saved;

  @override
  Future<Language?> readLanguage() async => saved;
}

class _FakeDeviceLocaleRepository implements DeviceLocaleRepository {
  _FakeDeviceLocaleRepository(this.device);

  final Language? device;

  @override
  Language? readDeviceLanguage() => device;
}

Future<Language> _resolve({Language? saved, Language? device}) => ResolveLocale(
  localeRepository: _FakeLocaleRepository(saved),
  deviceLocaleRepository: _FakeDeviceLocaleRepository(device),
)();

void main() {
  group('ResolveLocale', () {
    test('picks the saved language first', () async {
      expect(
        await _resolve(saved: Language.fr, device: Language.en),
        Language.fr,
      );
    });

    test("picks the phone's language when none is saved", () async {
      expect(await _resolve(device: Language.fr), Language.fr);
    });

    test('falls back to English otherwise', () async {
      expect(await _resolve(), Language.en);
    });
  });
}
