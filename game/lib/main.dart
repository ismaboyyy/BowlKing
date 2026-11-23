import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game/app/app.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/data/repositories/high_score_repository_impl.dart';
import 'package:game/data/repositories/bumpers_repository_impl.dart';
import 'package:game/data/repositories/locale_repository_impl.dart';
import 'package:game/device/datasources/audio_data_source.dart';
import 'package:game/device/datasources/motion_data_source.dart';
import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/device/datasources/vibration_data_source.dart';
import 'package:game/device/repositories/audio_repository_impl.dart';
import 'package:game/device/repositories/device_locale_repository_impl.dart';
import 'package:game/device/repositories/fake_throw_detector_repository.dart';
import 'package:game/device/repositories/haptics_repository_impl.dart';
import 'package:game/device/repositories/throw_detector_repository_impl.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

const bool _fakeGyroscope =
    !kReleaseMode && bool.fromEnvironment('FAKE_GYROSCOPE');
const bool _fakeAccelerometer =
    !kReleaseMode && bool.fromEnvironment('FAKE_ACCELEROMETER');
const bool _fakeThrowDetection = bool.fromEnvironment(
  'FAKE_THROW_DETECTION',
  defaultValue: true,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final realSensors = ThrowDetectorRepositoryImpl(MotionDataSource());
  final ThrowDetectorRepository throwDetector =
      _fakeGyroscope || _fakeAccelerometer
      ? FakeThrowDetectorRepository(
          detects: _fakeThrowDetection,
          faked: {
            if (_fakeGyroscope) MotionSensor.gyroscope,
            if (_fakeAccelerometer) MotionSensor.accelerometer,
          },
          sensors: realSensors,
        )
      : realSensors;
  final preferences = PreferencesDataSource();
  final localeRepository = LocaleRepositoryImpl(preferences);
  final deviceLocaleRepository = DeviceLocaleRepositoryImpl(
    const SystemLocaleDataSource(),
  );
  final localeCubit = LocaleCubit(
    ResolveLocale(localeRepository, deviceLocaleRepository),
    localeRepository,
  );
  final audioCubit = AudioCubit(AudioRepositoryImpl(AudioDataSource()));

  runApp(
    App(
      throwDetector: throwDetector,
      localeCubit: localeCubit,
      audioCubit: audioCubit,
      highScoreRepository: HighScoreRepositoryImpl(preferences),
      hapticsRepository: HapticsRepositoryImpl(VibrationDataSource()),
      bumpersRepository: BumpersRepositoryImpl(preferences),
    ),
  );
}
