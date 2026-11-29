abstract interface class HapticsRepository {
  Future<void> tap();

  Future<void> confirmThrow();

  Future<void> rejectThrow();

  Future<void> hitPins();
}
