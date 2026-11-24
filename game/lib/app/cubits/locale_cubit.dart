import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

const Duration _saveTimeout = Duration(milliseconds: 3_000);

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._resolveLocale, this._repository)
    : super(const LocaleState());

  final ResolveLocale _resolveLocale;
  final LocaleRepository _repository;
  Future<void> _saving = Future<void>.value();

  Future<void> resolve() async {
    final language = await _resolveLocale();
    if (!isClosed && !state.resolved) {
      emit(LocaleState(language: language, resolved: true));
    }
  }

  Future<void> selectLocale(Language language) async {
    if (isClosed || (state.resolved && state.language == language)) return;
    emit(LocaleState(language: language, resolved: true));
    // Keep rapid language changes in tap order on disk too.
    _saving = _saving.then((_) async {
      try {
        await _repository.saveLanguage(language).timeout(_saveTimeout);
      } on Exception {
        // The selected language still works for this session.
      }
    });
    await _saving;
  }
}
