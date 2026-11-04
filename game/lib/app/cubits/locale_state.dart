import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/language.dart';

class LocaleState extends Equatable {
  const LocaleState({this.language = Language.en, this.resolved = false});

  final Language language;
  final bool resolved;

  @override
  List<Object> get props => [language, resolved];
}
