import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/ball_weight_card.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/pages/game/power_header.dart';
import 'package:game/app/pages/game/quit_game_dialog.dart';
import 'package:game/app/pages/game/swing_view.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/aim_arrow.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/lane_slot.dart';
import 'package:game/app/widgets/lane_view.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/app/widgets/scorecard_view.dart';
import 'package:game/app/widgets/sky_background.dart';
import 'package:game/domain/entities/sound.dart';

class ThrowSetupView extends StatelessWidget {
  const ThrowSetupView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBackground(
      child: SafeArea(
        bottom: false,
        child: FitScreen(
          minHeight: HomeSizes.minHeight,
          builder: (context, size) => BlocBuilder<GameCubit, GameState>(
            builder: (context, state) =>
                _ThrowSetupScene(size: size, state: state),
          ),
        ),
      ),
    ),
  );
}

class _ThrowSetupScene extends StatelessWidget {
  const _ThrowSetupScene({required this.size, required this.state});

  final Size size;
  final GameState state;

  Future<void> _goHome(BuildContext context, bool started) async {
    context.read<AudioCubit>().play(Sound.buttonTap);
    final navigator = Navigator.of(context);
    if (!started || await askToQuitGame(context)) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final scorecard = state.scorecard;
    const laneTop = GameSizes.headerHeight + GameSizes.laneGap;
    return Stack(
      children: [
        // Lane with the pins, starting just below the scorecard and running on
        // to the bottom of the screen behind the card
        LaneSlot(
          top: laneTop,
          child: LaneView(
            pins: state.standingPins,
            bumpers: state.settings.bumpers,
          ),
        ),
        Positioned(
          top: HomeSizes.pagePadding,
          left: HomeSizes.pagePadding,
          right: HomeSizes.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HomeSizes.sectionGap,
            children: [
              // Top bar with the current frame and ball. The Home chip sits next
              // to it on Throw setup, and the swing power fills in next to it
              // once the aim is locked
              if (state.view == GameView.swing && state.aimConfirmed)
                PowerHeader(
                  label: text.frameBall(
                    scorecard.currentFrame + 1,
                    scorecard.currentBall,
                  ),
                  power: state.power,
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: HomeSizes.sectionGap,
                  children: [
                    Flexible(
                      child: InfoChip(
                        label: text.frameBall(
                          scorecard.currentFrame + 1,
                          scorecard.currentBall,
                        ),
                      ),
                    ),
                    if (state.view == GameView.throwSetup)
                      OptionChip(
                        key: const ValueKey('home'),
                        label: text.home,
                        selected: false,
                        onSelected: () => _goHome(context, scorecard.isStarted),
                      ),
                  ],
                ),
              // Scorecard with the marks and running totals of every frame
              ScorecardView(scorecard: scorecard),
            ],
          ),
        ),
        // Aim on the lane above the controls for the current phase
        Positioned(
          bottom: HomeSizes.pagePadding + MediaQuery.paddingOf(context).bottom,
          left: HomeSizes.pagePadding,
          right: HomeSizes.pagePadding,
          child: state.view == GameView.swing
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HomeSizes.sectionGap,
                  children: [
                    Center(
                      child: _LaneAim(
                        angle: state.aimAngle,
                        ready: state.aimReady,
                      ),
                    ),
                    const SwingView(),
                  ],
                )
              : BallWeightCard(weight: state.weight),
        ),
      ],
    );
  }
}

class _LaneAim extends StatelessWidget {
  const _LaneAim({required this.angle, required this.ready});

  final double angle;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final degrees = (angle * 180 / pi).round();
    final direction = degrees == 0
        ? text.aimCenter
        : degrees < 0
        ? text.aimLeft(-degrees)
        : text.aimRight(degrees);
    return AimArrow(
      angle: angle,
      ready: ready,
      label: ready ? direction : text.aimCalibrating,
    );
  }
}
