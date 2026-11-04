abstract interface class HighScoreRepository {
  Future<int> readHighScore();

  /// Saves only scores strictly greater than the stored record.
  Future<void> saveHighScore(int score);
}
