abstract interface class LaneGuidesRepository {
  /// Null when nothing is saved yet.
  Future<bool?> readLaneGuides();

  Future<void> saveLaneGuides(bool on);
}
