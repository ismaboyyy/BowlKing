import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/pages/game/quit_game_dialog.dart';
import 'package:game/app/pages/game/throw_setup_view.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/scorecard.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/audio_repository.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/play_throw.dart';

class _FakeAudioRepository implements AudioRepository {
  final List<Sound> played = [];

  @override
  Future<void> play(Sound sound) async => played.add(sound);

  @override
  Future<void> stop(Sound sound) async {}

  @override
  Future<void> startMusic() async {}

  @override
  Future<void> pauseMusic() async {}

  @override
  Future<void> resumeMusic() async {}
}

/// Starts on a game with a ball thrown, which only Result can do for now.
class _FakeThrowDetectorRepository implements ThrowDetectorRepository {
  @override
  Future<Set<MotionSensor>> findMissingSensors() async => {};

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) => Completer<ThrowDetection>().future;

  @override
  void cancelDetection() {}
}

class _FakeHapticsRepository implements HapticsRepository {
  @override
  Future<void> tap() async {}

  @override
  Future<void> confirmThrow() async {}

  @override
  Future<void> rejectThrow() async {}

  @override
  Future<void> hitPins() async {}
}

final ThrowDetectorRepository _throwDetector = _FakeThrowDetectorRepository();

class _StartedGameCubit extends GameCubit {
  _StartedGameCubit(GameSettings settings)
    : super(
        settings,
        playThrow: PlayThrow(_throwDetector, _FakeHapticsRepository()),
        throwDetector: _throwDetector,
      ) {
    emit(GameState(settings, scorecard: Scorecard(settings).addBall(3)));
  }
}

void main() {
  for (final language in ['en', 'fr']) {
    testWidgets('asks before quitting a started game in $language', (
      tester,
    ) async {
      final audio = _FakeAudioRepository();
      final audioCubit = AudioCubit(audio);
      addTearDown(audioCubit.close);
      final game = _StartedGameCubit(GameSettings());
      addTearDown(game.close);
      await tester.pumpWidget(
        RepositoryProvider<HapticsRepository>.value(
          value: _FakeHapticsRepository(),
          child: BlocProvider.value(
            value: audioCubit,
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider<GameCubit>.value(
                          value: game,
                          child: const ThrowSetupView(),
                        ),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final text = AppLocalizations.of(
        tester.element(find.byType(ThrowSetupView)),
      );

      await tester.tap(find.byKey(const ValueKey('home')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(QuitGameDialog), findsOneWidget);
      expect(find.text(text.quitTitle), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(text.quitTitle)).style?.fontSize,
        AppTextStyles.dialogTitle.fontSize,
      );
      expect(find.text(text.quitMessage), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(text.keepPlaying).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(QuitGameDialog), findsNothing);
      expect(find.byType(ThrowSetupView), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('home')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byType(SecondaryButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(QuitGameDialog), findsNothing);
      expect(find.byType(ThrowSetupView), findsNothing);
      expect(audio.played, List.filled(4, Sound.buttonTap));
    });
  }
}
