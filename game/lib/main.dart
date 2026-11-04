import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game/app/app.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/data/datasources/preferences_data_source.dart';
import 'package:game/data/repositories/high_score_repository_impl.dart';
import 'package:game/data/repositories/locale_repository_impl.dart';
import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/device/repositories/device_locale_repository_impl.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final preferences = PreferencesDataSource();
  final localeRepository = LocaleRepositoryImpl(preferences);
  final deviceLocaleRepository = DeviceLocaleRepositoryImpl(
    const SystemLocaleDataSource(),
  );
  final localeCubit = LocaleCubit(
    ResolveLocale(localeRepository, deviceLocaleRepository),
    localeRepository,
  );
  runApp(
    App(
      localeCubit: localeCubit,
      highScoreRepository: HighScoreRepositoryImpl(preferences),
    ),
  );
  await localeCubit.resolve();
}
