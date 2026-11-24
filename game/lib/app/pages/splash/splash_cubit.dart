import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/splash/splash_state.dart';
import 'package:game/domain/entities/motion_sensor.dart';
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
    final (_, missing, _) = await (
      Future<void>.delayed(_splashTime),
      _throwDetector.findMissingSensors().catchError(
        (Object _) => MotionSensor.values.toSet(),
        test: (Object error) => error is Exception,
      ),
      _languageSet,
    ).wait;
    if (isClosed) return;
    emit(missing.isEmpty ? const SplashReady() : SplashNoMotionSensor(missing));
  }
}
