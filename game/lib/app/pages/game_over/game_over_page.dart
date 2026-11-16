import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game_over/game_over_card.dart';
import 'package:game/app/pages/game_over/game_over_cubit.dart';
import 'package:game/app/pages/game_over/game_over_state.dart';
import 'package:game/app/theme/game_over_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/app/widgets/sky_background.dart';
import 'package:game/domain/entities/game_result.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/usecases/save_high_score.dart';

class GameOverPage extends StatelessWidget {
  const GameOverPage({
    super.key,
    required this.result,
    required this.onPlayAgain,
  });

  final GameResult result;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: BlocProvider(
      create: (context) {
        context.read<AudioCubit>().play(Sound.gameOver);
        return GameOverCubit(SaveHighScore(context.read<HighScoreRepository>()))
          ..saveScore(result.finalScore);
      },
      child: BlocConsumer<GameOverCubit, GameOverState>(
        listener: _onState,
        builder: (context, state) => Scaffold(
          body: SkyBackground(
            child: SafeArea(
              child: FitScreen(
                minHeight: HomeSizes.minHeight,
                builder: (context, size) => Padding(
                  padding: const EdgeInsets.all(HomeSizes.pagePadding),
                  child: Column(
                    children: [
                      // Results card at the top with the final score and frames
                      const SizedBox(height: GameOverSizes.cardTop),
                      GameOverCard(
                        result: result,
                        newHighScore: state.newHighScore,
                      ),
                      const Spacer(),
                      // Bottom actions to return Home or start another game
                      _GameOverActions(enabled: !state.saving),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void _onState(BuildContext context, GameOverState state) {
    final audio = context.read<AudioCubit>();
    if (state.destination == null) {
      if (state.newHighScore) audio.play(Sound.newHighScore);
      return;
    }
    audio.play(Sound.buttonTap);
    final navigator = Navigator.of(context);
    switch (state.destination!) {
      case GameOverDestination.home:
        navigator.popUntil((route) => route.isFirst);
      case GameOverDestination.playAgain:
        onPlayAgain();
    }
  }
}

class _GameOverActions extends StatelessWidget {
  const _GameOverActions({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cubit = context.read<GameOverCubit>();
    return Row(
      spacing: HomeSizes.sectionGap,
      children: [
        Expanded(
          flex: GameOverSizes.homeFlex,
          child: SecondaryButton(
            label: text.home,
            onPressed: enabled ? cubit.home : null,
          ),
        ),
        Expanded(
          flex: GameOverSizes.playAgainFlex,
          child: PrimaryButton(
            label: text.playAgain,
            onPressed: enabled ? cubit.playAgain : null,
          ),
        ),
      ],
    );
  }
}
