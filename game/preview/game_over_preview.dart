import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_page.dart';
import 'package:game/app/pages/game_over/game_over_page.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/device/datasources/audio_data_source.dart';
import 'package:game/device/datasources/system_locale_data_source.dart';
import 'package:game/device/datasources/vibration_data_source.dart';
import 'package:game/device/repositories/audio_repository_impl.dart';
import 'package:game/device/repositories/device_locale_repository_impl.dart';
import 'package:game/device/repositories/haptics_repository_impl.dart';
import 'package:game/device/repositories/fake_throw_detector_repository.dart';
import 'package:game/domain/entities/game_result.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/entities/scorecard.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/repositories/bumpers_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

const String _language = String.fromEnvironment(
  'PREVIEW_LOCALE',
  defaultValue: 'en',
);
const int _previousScore = int.fromEnvironment(
  'PREVIEW_HIGH_SCORE',
  defaultValue: 128,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = _PreviewHighScoreRepository();
  final localeRepository = _PreviewLocaleRepository();
  final locale = LocaleCubit(
    ResolveLocale(
      localeRepository,
      DeviceLocaleRepositoryImpl(const SystemLocaleDataSource()),
    ),
    localeRepository,
  )..selectLocale(_language == 'fr' ? Language.fr : Language.en);
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<HighScoreRepository>.value(value: repository),
        RepositoryProvider<BumpersRepository>(
          create: (_) => _PreviewBumpersRepository(),
        ),
        RepositoryProvider<ThrowDetectorRepository>(
          create: (_) => FakeThrowDetectorRepository(),
        ),
        RepositoryProvider<HapticsRepository>(
          create: (_) => HapticsRepositoryImpl(VibrationDataSource()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AudioCubit(AudioRepositoryImpl(AudioDataSource())),
          ),
          BlocProvider.value(value: locale),
        ],
        child: BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, state) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: Locale(state.language.name),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(fontFamily: AppTextStyles.body.fontFamily),
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.maxTextScale,
              child: child!,
            ),
            home: BlocProvider(
              create: (context) =>
                  HomeCubit(repository, context.read<BumpersRepository>())
                    ..load(),
              child: const _PreviewHome(),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PreviewHome extends StatefulWidget {
  const _PreviewHome();

  @override
  State<_PreviewHome> createState() => _PreviewHomeState();
}

class _PreviewHomeState extends State<_PreviewHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final settings = GameSettings();
      var scorecard = Scorecard(settings);
      for (final pins in [
        7,
        2,
        10,
        8,
        1,
        9,
        1,
        10,
        7,
        2,
        7,
        3,
        10,
        8,
        1,
        6,
        3,
      ]) {
        scorecard = scorecard.addBall(pins);
      }
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => GameOverPage(
            onPlayAgain: () async {
              await Navigator.of(context).pushReplacement<void, void>(
                MaterialPageRoute(builder: (_) => GamePage(settings: settings)),
              );
              if (mounted) await context.read<HomeCubit>().load();
            },
            result: GameResult(
              settings: settings,
              scorecard: scorecard,
              finalScore: scorecard.runningTotals.last!,
            ),
          ),
        ),
      );
      if (mounted) await context.read<HomeCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) => const HomePage();
}

class _PreviewHighScoreRepository implements HighScoreRepository {
  int _score = _previousScore;

  @override
  Future<int> readHighScore() async => _score;

  @override
  Future<void> saveHighScore(int score) async {
    if (score > _score) _score = score;
  }
}

class _PreviewLocaleRepository implements LocaleRepository {
  Language? _language;

  @override
  Future<Language?> readLanguage() async => _language;

  @override
  Future<void> saveLanguage(Language language) async => _language = language;
}

class _PreviewBumpersRepository implements BumpersRepository {
  bool? _bumpers;

  @override
  Future<bool?> readBumpers() async => _bumpers;

  @override
  Future<void> saveBumpers(bool on) async => _bumpers = on;
}
