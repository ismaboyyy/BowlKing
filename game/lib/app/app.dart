import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/splash/splash_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.throwDetector,
    required this.localeCubit,
    required this.languageSet,
  });

  final ThrowDetectorRepository throwDetector;
  final LocaleCubit localeCubit;

  /// Completes once [localeCubit] has set the language.
  final Future<void> languageSet;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: throwDetector,
      child: BlocProvider.value(
        value: localeCubit,
        child: BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, state) => MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            locale: switch (state) {
              LocaleResolving() => null,
              LocaleSet(:final language) => Locale(language.name),
            },
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(fontFamily: AppTextStyles.body.fontFamily),
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.maxTextScale,
              child: child!,
            ),
            home: SplashPage(languageSet: languageSet),
          ),
        ),
      ),
    );
  }
}
