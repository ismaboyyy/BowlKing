import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/pages/game/result_view.dart';
import 'package:game/app/pages/game/swing_view.dart';
import 'package:game/app/pages/game/throw_not_detected_view.dart';
import 'package:game/app/pages/game/throw_setup_view.dart';
import 'package:game/app/pages/game_over/game_over_page.dart';
import 'package:game/app/pages/no_motion_sensor/no_motion_sensor_page.dart';
import 'package:game/app/widgets/fade_route.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/play_throw.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key, required this.settings});

  final GameSettings settings;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: BlocProvider(
      create: (context) {
        final throwDetector = context.read<ThrowDetectorRepository>();
        return GameCubit(
          settings,
          playThrow: PlayThrow(
            throwDetector,
            context.read<HapticsRepository>(),
          ),
          throwDetector: throwDetector,
        );
      },
      child: BlocListener<GameCubit, GameState>(
        listenWhen: (previous, current) =>
            previous.lostSensors.isEmpty && current.lostSensors.isNotEmpty,
        listener: _showNoMotionSensor,
        child: BlocSelector<GameCubit, GameState, GameView>(
          selector: (state) => state.view,
          builder: (context, view) => switch (view) {
            GameView.throwSetup => const ThrowSetupView(),
            GameView.swing => const SwingView(),
            GameView.result => const ResultView(),
            GameView.notDetected => const ThrowNotDetectedView(),
            GameView.finished => GameOverPage(
              result: context.read<GameCubit>().result,
              onPlayAgain: context.read<GameCubit>().playAgain,
            ),
          },
        ),
      ),
    ),
  );

  void _showNoMotionSensor(BuildContext context, GameState state) {
    context.read<AudioCubit>().play(Sound.noMotionSensor);
    Navigator.of(context).pushAndRemoveUntil(
      FadeRoute(NoMotionSensorPage(missing: state.lostSensors)),
      (_) => false,
    );
  }
}
