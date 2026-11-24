import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

import 'dart:async';

import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';

class FakeLocaleRepository implements LocaleRepository {
  Language? language;
  bool fail = false;
  final List<Language> saved = [];
  Completer<Language?>? pending;

  @override
  Future<Language?> readLanguage() async {
    if (fail) throw Exception('Storage unavailable');
    return pending?.future ?? language;
  }

  @override
  Future<void> saveLanguage(Language language) async {
    if (fail) throw Exception('Storage unavailable');
    saved.add(language);
    this.language = language;
  }
}

class FakeDeviceLocaleRepository implements DeviceLocaleRepository {
  FakeDeviceLocaleRepository([this.language]);
  Language? language;

  @override
  Language? readDeviceLanguage() => language;
}

void main() {
  test('saved language wins over the phone', () async {
    final saved = FakeLocaleRepository()..language = Language.fr;
    expect(
      await ResolveLocale(saved, FakeDeviceLocaleRepository(Language.en))(),
      Language.fr,
    );
  });

  for (final language in Language.values) {
    test('uses supported phone language ${language.name}', () async {
      expect(
        await ResolveLocale(
          FakeLocaleRepository(),
          FakeDeviceLocaleRepository(language),
        )(),
        language,
      );
    });
  }

  test('unsupported phone language falls back to English', () async {
    expect(
      await ResolveLocale(
        FakeLocaleRepository(),
        FakeDeviceLocaleRepository(),
      )(),
      Language.en,
    );
  });

  test('storage failure falls back to the phone', () async {
    expect(
      await ResolveLocale(
        FakeLocaleRepository()..fail = true,
        FakeDeviceLocaleRepository(Language.fr),
      )(),
      Language.fr,
    );
  });

  test('a programming error is not swallowed', () async {
    final repository = FakeLocaleRepository()..pending = Completer();
    final resolving = ResolveLocale(
      repository,
      FakeDeviceLocaleRepository(Language.fr),
    )();
    repository.pending!.completeError(StateError('Bug'));
    await expectLater(resolving, throwsStateError);
  });
}
