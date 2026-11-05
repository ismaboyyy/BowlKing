import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';

class FakeLocaleRepository implements LocaleRepository {
  Language? language;
  bool fail = false;
  final List<Language> saved = [];
  Completer<Language?>? pending;

  @override
  Future<Language?> readLanguage() async {
    if (fail) throw StateError('Storage unavailable');
    return pending?.future ?? language;
  }

  @override
  Future<void> saveLanguage(Language language) async {
    if (fail) throw StateError('Storage unavailable');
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
  late FakeLocaleRepository repository;
  setUp(() => repository = FakeLocaleRepository());

  LocaleCubit buildCubit() => LocaleCubit(
    ResolveLocale(repository, FakeDeviceLocaleRepository(Language.fr)),
    repository,
  );

  blocTest<LocaleCubit, LocaleState>(
    'resolves the phone language',
    build: buildCubit,
    act: (cubit) => cubit.resolve(),
    expect: () => [const LocaleState(language: Language.fr, resolved: true)],
  );

  blocTest<LocaleCubit, LocaleState>(
    'changes the UI even when saving fails',
    build: () {
      repository.fail = true;
      return buildCubit();
    },
    act: (cubit) => cubit.selectLocale(Language.fr),
    expect: () => [const LocaleState(language: Language.fr, resolved: true)],
  );

  test('rapid taps are persisted in order', () async {
    final cubit = buildCubit();
    await Future.wait([
      cubit.selectLocale(Language.fr),
      cubit.selectLocale(Language.en),
      cubit.selectLocale(Language.fr),
    ]);
    expect(repository.saved, [Language.fr, Language.en, Language.fr]);
    await cubit.close();
  });

  test('a late initial read does not undo the player selection', () async {
    repository.pending = Completer<Language?>();
    final cubit = buildCubit();
    final resolving = cubit.resolve();
    await cubit.selectLocale(Language.en);
    repository.pending!.complete(Language.fr);
    await resolving;
    expect(cubit.state.language, Language.en);
    await cubit.close();
  });

  test('closing during resolution does not emit', () async {
    repository.pending = Completer<Language?>();
    final cubit = buildCubit();
    final resolving = cubit.resolve();
    await cubit.close();
    repository.pending!.complete(Language.fr);
    await resolving;
    expect(cubit.state.resolved, isFalse);
  });
}
