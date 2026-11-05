import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/splash/splash_state.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

const Duration jingleLength = Duration(milliseconds: 2_088);
const Duration splashDuration = Duration(milliseconds: 3_000);

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required this._throwDetector,
    required this._languageSet,
    this._splashTime = splashDuration,
  }) : super(const SplashLoading());

  final ThrowDetectorRepository _throwDetector;
  final Future<void> _languageSet;
  final Duration _splashTime;

  Future<void> start() async {
    final (_, gyroscopeFound, _) = await (
      Future<void>.delayed(_splashTime),
      _throwDetector.hasGyroscope().catchError((Object _) => false),
      _languageSet,
    ).wait;
    if (isClosed) return;
    emit(gyroscopeFound ? const SplashReady() : const SplashNoGyroscope());
  }
}
