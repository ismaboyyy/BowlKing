import 'package:flutter_test/flutter_test.dart';
import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/data/repositories/high_score_repository_impl.dart';
import 'package:game/data/repositories/lane_guides_repository_impl.dart';
import 'package:game/data/repositories/locale_repository_impl.dart';
import 'package:game/domain/entities/language.dart';

class _MemorySource implements PreferencesDataSource {
  int? score;
  String? language;
  bool fail = false;
  int writes = 0;

  @override
  Future<int?> readHighScore() async {
    if (fail) throw StateError('Storage unavailable');
    return score;
  }

  @override
  Future<void> writeHighScore(int score) async {
    this.score = score;
    writes++;
  }

  bool? laneGuides;

  @override
  Future<bool?> readLaneGuides() async => laneGuides;

  @override
  Future<void> writeLaneGuides(bool on) async {
    laneGuides = on;
  }

  @override
  Future<String?> readLocale() async => language;

  @override
  Future<void> writeLocale(String language) async {
    this.language = language;
  }
}

void main() {
  test('missing record is zero', () async {
    expect(await HighScoreRepositoryImpl(_MemorySource()).readHighScore(), 0);
  });

  test('only a strictly greater score is written', () async {
    final source = _MemorySource()..score = 128;
    final repository = HighScoreRepositoryImpl(source);
    await repository.saveHighScore(0);
    await repository.saveHighScore(127);
    await repository.saveHighScore(128);
    expect(source.writes, 0);
    await repository.saveHighScore(129);
    expect(source.score, 129);
    expect(source.writes, 1);
  });

  test(
    'storage failures reach the caller without overwriting a record',
    () async {
      final source = _MemorySource()
        ..score = 128
        ..fail = true;
      final repository = HighScoreRepositoryImpl(source);
      await expectLater(repository.readHighScore(), throwsStateError);
      await expectLater(repository.saveHighScore(129), throwsStateError);
      expect(source.writes, 0);
    },
  );

  test('unknown saved locale is ignored', () async {
    final source = _MemorySource()..language = 'de';
    expect(await LocaleRepositoryImpl(source).readLanguage(), isNull);
  });

  test('lane guides are absent until saved, then round trip', () async {
    final repository = LaneGuidesRepositoryImpl(_MemorySource());
    expect(await repository.readLaneGuides(), isNull);
    await repository.saveLaneGuides(false);
    expect(await repository.readLaneGuides(), isFalse);
  });

  for (final language in Language.values) {
    test('locale ${language.name} round trips', () async {
      final repository = LocaleRepositoryImpl(_MemorySource());
      await repository.saveLanguage(language);
      expect(await repository.readLanguage(), language);
    });
  }
}
