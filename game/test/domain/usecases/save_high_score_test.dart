import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/usecases/save_high_score.dart';

class MemoryHighScoreRepository implements HighScoreRepository {
  int score = 100;
  int writes = 0;
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<int> readHighScore() async {
    if (failRead) throw StateError('Storage unavailable');
    return score;
  }

  @override
  Future<void> saveHighScore(int score) async {
    if (failWrite) throw StateError('Storage unavailable');
    writes++;
    this.score = score;
  }
}

void main() {
  test('saves only a strictly greater score', () async {
    final repository = MemoryHighScoreRepository();
    final save = SaveHighScore(repository);
    expect(await save(99), isFalse);
    expect(await save(100), isFalse);
    expect(repository.writes, 0);
    expect(await save(101), isTrue);
    expect(repository.score, 101);
    expect(repository.writes, 1);
  });

  test('a zero score is not a new record on a first game', () async {
    final repository = MemoryHighScoreRepository()..score = 0;
    expect(await SaveHighScore(repository)(0), isFalse);
    expect(repository.writes, 0);
  });

  test('read and write errors reach the Cubit', () async {
    for (final failsReading in [true, false]) {
      final repository = MemoryHighScoreRepository()
        ..failRead = failsReading
        ..failWrite = !failsReading;
      await expectLater(SaveHighScore(repository)(101), throwsStateError);
    }
  });
}
