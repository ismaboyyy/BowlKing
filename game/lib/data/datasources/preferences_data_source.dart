import 'package:shared_preferences/shared_preferences.dart';

const String highScoreKey = 'highScore';
const String localeKey = 'locale';
const String bumpersKey = 'bumpers';
const Duration _storageTimeout = Duration(milliseconds: 3_000);

class PreferencesDataSource {
  PreferencesDataSource([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  Future<int?> readHighScore() =>
      _preferences.getInt(highScoreKey).timeout(_storageTimeout);

  Future<void> writeHighScore(int score) =>
      _preferences.setInt(highScoreKey, score).timeout(_storageTimeout);

  Future<String?> readLocale() =>
      _preferences.getString(localeKey).timeout(_storageTimeout);

  Future<void> writeLocale(String language) =>
      _preferences.setString(localeKey, language).timeout(_storageTimeout);

  Future<bool?> readBumpers() =>
      _preferences.getBool(bumpersKey).timeout(_storageTimeout);

  Future<void> writeBumpers(bool on) =>
      _preferences.setBool(bumpersKey, on).timeout(_storageTimeout);
}
