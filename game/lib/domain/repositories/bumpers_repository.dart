abstract interface class BumpersRepository {
  /// Null when nothing is saved yet.
  Future<bool?> readBumpers();

  Future<void> saveBumpers(bool on);
}
