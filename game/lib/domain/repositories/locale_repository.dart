import 'package:game/domain/entities/language.dart';

abstract interface class LocaleRepository {
  /// Null when no language is saved or it cannot be read.
  Future<Language?> readLanguage();
}
