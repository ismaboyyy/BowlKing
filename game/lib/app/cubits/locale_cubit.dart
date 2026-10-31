import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._resolveLocale) : super(const LocaleResolving());

  final ResolveLocale _resolveLocale;

  Future<void> resolve() async {
    final language = await _resolveLocale().catchError(
      (Object _) => fallbackLanguage,
    );
    if (isClosed) return;
    emit(LocaleSet(language));
  }
}
