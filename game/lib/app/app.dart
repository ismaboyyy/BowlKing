import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/splash/splash_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/domain/repositories/bumpers_repository.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.throwDetector,
    required this.localeCubit,
    required this.audioCubit,
    required this.highScoreRepository,
    required this.hapticsRepository,
    required this.bumpersRepository,
  });

  final ThrowDetectorRepository throwDetector;
  final LocaleCubit localeCubit;
  final AudioCubit audioCubit;
  final HighScoreRepository highScoreRepository;
  final HapticsRepository hapticsRepository;
  final BumpersRepository bumpersRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: throwDetector),
        RepositoryProvider.value(value: highScoreRepository),
        RepositoryProvider.value(value: hapticsRepository),
        RepositoryProvider.value(value: bumpersRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: localeCubit),
          BlocProvider.value(value: audioCubit),
        ],
        child: _MusicLifecycle(
          audio: audioCubit,
          child: BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, state) => MaterialApp(
              locale: Locale(state.language.name),
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appTitle,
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
      ),
    );
  }
}

/// Pauses the music while the app is in the background.
class _MusicLifecycle extends StatefulWidget {
  const _MusicLifecycle({required this.audio, required this.child});

  final AudioCubit audio;
  final Widget child;

  @override
  State<_MusicLifecycle> createState() => _MusicLifecycleState();
}

class _MusicLifecycleState extends State<_MusicLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onHide: widget.audio.pauseMusic,
      onShow: widget.audio.resumeMusic,
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
