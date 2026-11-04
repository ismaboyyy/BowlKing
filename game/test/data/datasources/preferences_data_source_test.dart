import 'package:flutter_test/flutter_test.dart';
import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryPreferences extends Fake implements SharedPreferencesAsync {
  final Map<String, Object> values = {};

  @override
  Future<int?> getInt(String key) async => values[key] as int?;

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<void> setInt(String key, int value) async {
    values[key] = value;
  }

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  test('record and locale use the agreed storage keys', () async {
    final preferences = _MemoryPreferences();
    final source = PreferencesDataSource(preferences);
    await source.writeHighScore(128);
    await source.writeLocale('fr');
    expect(preferences.values, {'highScore': 128, 'locale': 'fr'});
    expect(await source.readHighScore(), 128);
    expect(await source.readLocale(), 'fr');
  });

  test('missing preferences remain absent', () async {
    final source = PreferencesDataSource(_MemoryPreferences());
    expect(await source.readHighScore(), isNull);
    expect(await source.readLocale(), isNull);
  });
}
