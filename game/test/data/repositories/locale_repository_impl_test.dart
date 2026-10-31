import 'package:flutter_test/flutter_test.dart';
import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/data/repositories/locale_repository_impl.dart';
import 'package:game/domain/entities/language.dart';

class _FakePreferencesDataSource implements PreferencesDataSource {
  _FakePreferencesDataSource({this.values = const {}, this.fails = false});

  final Map<String, String> values;
  final bool fails;

  @override
  Future<String?> readString(String key) async {
    if (fails) throw Exception('storage unavailable');
    return values[key];
  }
}

void main() {
  group('LocaleRepositoryImpl', () {
    test('reads the saved language under the locale key', () async {
      for (final language in Language.values) {
        final repository = LocaleRepositoryImpl(
          _FakePreferencesDataSource(values: {'locale': language.name}),
        );

        expect(await repository.readLanguage(), language);
      }
    });

    test('gives null when nothing is saved', () async {
      final repository = LocaleRepositoryImpl(_FakePreferencesDataSource());

      expect(await repository.readLanguage(), isNull);
    });

    test('gives null for an unknown language', () async {
      final repository = LocaleRepositoryImpl(
        _FakePreferencesDataSource(values: {'locale': 'de'}),
      );

      expect(await repository.readLanguage(), isNull);
    });

    test('gives null when the storage fails', () async {
      final repository = LocaleRepositoryImpl(
        _FakePreferencesDataSource(fails: true),
      );

      expect(await repository.readLanguage(), isNull);
    });
  });
}
