abstract interface class HapticsRepository {
  Future<void> confirmThrow();

  Future<void> rejectThrow();
}
