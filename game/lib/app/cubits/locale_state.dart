import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/language.dart';

sealed class LocaleState extends Equatable {
  const LocaleState();

  @override
  List<Object> get props => [];
}

class LocaleResolving extends LocaleState {
  const LocaleResolving();
}

class LocaleSet extends LocaleState {
  const LocaleSet(this.language);

  final Language language;

  @override
  List<Object> get props => [language];
}
