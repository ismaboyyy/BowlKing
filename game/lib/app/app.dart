import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/splash/splash_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.throwDetector,
    required this.localeCubit,
    required this.highScoreRepository,
  });

  final ThrowDetectorRepository throwDetector;
  final LocaleCubit localeCubit;
  final HighScoreRepository highScoreRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: throwDetector),
        RepositoryProvider.value(value: highScoreRepository),
      ],
      child: BlocProvider.value(
        value: localeCubit,
        child: BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, state) => MaterialApp(
            locale: Locale(state.language.name),
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(fontFamily: AppTextStyles.body.fontFamily),
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.maxTextScale,
              child: child!,
            ),
            home: const SplashPage(),
          ),
        ),
      ),
    );
  }
}
