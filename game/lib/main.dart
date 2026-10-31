import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game/app/app.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/data/repositories/locale_repository_impl.dart';
import 'package:game/device/datasources/gyroscope_data_source.dart';
import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/device/repositories/device_locale_repository_impl.dart';
import 'package:game/device/repositories/fake_throw_detector_repository.dart';
import 'package:game/device/repositories/throw_detector_repository_impl.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

const bool _fakeGyroscope =
    !kReleaseMode && bool.fromEnvironment('FAKE_GYROSCOPE');
const bool _fakeThrowDetection = bool.fromEnvironment(
  'FAKE_THROW_DETECTION',
  defaultValue: true,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final ThrowDetectorRepository throwDetector = _fakeGyroscope
      ? FakeThrowDetectorRepository(detects: _fakeThrowDetection)
      : ThrowDetectorRepositoryImpl(GyroscopeDataSource());
  final localeCubit = LocaleCubit(
    ResolveLocale(
      localeRepository: LocaleRepositoryImpl(PreferencesDataSource()),
      deviceLocaleRepository: const DeviceLocaleRepositoryImpl(
        SystemLocaleDataSource(),
      ),
    ),
  );
  final languageSet = localeCubit.resolve();
  // TODO: start the jingle, then the background music, once audio exists.

  runApp(
    App(
      throwDetector: throwDetector,
      localeCubit: localeCubit,
      languageSet: languageSet,
    ),
  );
}
