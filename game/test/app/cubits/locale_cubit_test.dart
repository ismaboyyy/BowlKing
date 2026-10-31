import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

class _FakeLocaleRepository implements LocaleRepository {
  _FakeLocaleRepository({this.saved, this.fails = false});

  final Language? saved;
  final bool fails;

  @override
  Future<Language?> readLanguage() async {
    if (fails) throw Exception('storage unavailable');
    return saved;
  }
}

class _FakeDeviceLocaleRepository implements DeviceLocaleRepository {
  @override
  Language? readDeviceLanguage() => null;
}

LocaleCubit _cubit(LocaleRepository localeRepository) => LocaleCubit(
  ResolveLocale(
    localeRepository: localeRepository,
    deviceLocaleRepository: _FakeDeviceLocaleRepository(),
  ),
);

void main() {
  group('LocaleCubit', () {
    test('starts resolving', () {
      expect(_cubit(_FakeLocaleRepository()).state, const LocaleResolving());
    });

    blocTest<LocaleCubit, LocaleState>(
      'sets the resolved language',
      build: () => _cubit(_FakeLocaleRepository(saved: Language.fr)),
      act: (cubit) => cubit.resolve(),
      expect: () => [const LocaleSet(Language.fr)],
    );

    blocTest<LocaleCubit, LocaleState>(
      'falls back to English when resolving fails',
      build: () => _cubit(_FakeLocaleRepository(fails: true)),
      act: (cubit) => cubit.resolve(),
      expect: () => [const LocaleSet(Language.en)],
    );
  });
}
