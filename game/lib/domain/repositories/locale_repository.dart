import 'package:game/domain/entities/language.dart';

abstract interface class LocaleRepository {
  Future<Language?> readLanguage();
  Future<void> saveLanguage(Language language);
}
