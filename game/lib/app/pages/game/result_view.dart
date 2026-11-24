import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/pages/game/throw_animation.dart';
import 'package:game/app/pages/game/thrown_ball.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/lane_slot.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/sky_background.dart';
import 'package:game/domain/entities/ball_call.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/haptics_repository.dart';

/// After the hero text appears, the time it takes to pop and settle.
const Duration _nextDelay = Duration(milliseconds: 600);
const Duration _revealDuration = Duration(milliseconds: 400);

/// In card heights, how far below its place the card starts rising.
const double _revealDrop = 0.4;

class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBackground(
      child: SafeArea(
        bottom: false,
        child: FitScreen(
          minHeight: HomeSizes.minHeight,
          builder: (context, size) => BlocBuilder<GameCubit, GameState>(
            buildWhen: (previous, current) =>
                previous.thrownBall != current.thrownBall,
            builder: (context, state) => _ResultScene(size: size, state: state),
          ),
        ),
      ),
    ),
  );
}

class _ResultScene extends StatefulWidget {
  const _ResultScene({required this.size, required this.state});

  final Size size;
  final GameState state;

  @override
  State<_ResultScene> createState() => _ResultSceneState();
}

class _ResultSceneState extends State<_ResultScene> {
  var _nextShown = false;
  Timer? _showNext;

  GameState get state => widget.state;

  void _onHeroShown() {
    _showNext = Timer(_nextDelay, () {
      if (mounted) setState(() => _nextShown = true);
    });
  }

  @override
  void dispose() {
    _showNext?.cancel();
    super.dispose();
  }

  String? _heroOf(AppLocalizations text, BallCall call) => switch (call) {
    BallCall.strike => text.strike,
    BallCall.spare => text.spare,
    BallCall.gutter => text.gutter,
    BallCall.miss => text.miss,
    BallCall.none => null,
  };

  String _labelOf(AppLocalizations text, NextStep step) => switch (step) {
    NextStep.nextBall => text.nextBall,
    NextStep.nextFrame => text.nextFrame,
    NextStep.finalScore => text.finalScore,
  };

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final ball = state.thrownBall!;
    const laneTop =
        HomeSizes.pagePadding + HomeSizes.controlHeight + GameSizes.laneGap;
    return Stack(
      children: [
        // Lane where the ball rolls and the pins fall, from under the info chip
        // to the bottom of the screen
        LaneSlot(
          top: laneTop,
          child: _Throw(
            ball: ball,
            weight: state.weight,
            bumpers: state.settings.bumpers,
            heroText: _heroOf(text, ball.call),
            onHeroShown: _onHeroShown,
          ),
        ),
        // Top chip with the frame and ball just played
        Positioned(
          top: HomeSizes.pagePadding,
          left: HomeSizes.pagePadding,
          child: InfoChip(label: text.frameBall(ball.frame, ball.ball)),
        ),
        // Throw power on the right while the ball rolls
        Positioned.fill(
          right: HomeSizes.pagePadding,
          child: Align(
            alignment: GameSizes.powerBarAlignment,
            child: _ThrowPower(power: ball.result.power),
          ),
        ),
        // Bottom button to continue after the result
        Positioned(
          bottom: HomeSizes.pagePadding + MediaQuery.paddingOf(context).bottom,
          left: HomeSizes.pagePadding,
          right: HomeSizes.pagePadding,
          child: _Reveal(
            shown: _nextShown,
            child: CandyCard(
              child: PrimaryButton(
                label: _labelOf(text, state.nextStep),
                onPressed: () {
                  context.read<AudioCubit>().play(Sound.buttonTap);
                  context.read<GameCubit>().nextThrow();
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThrowPower extends StatelessWidget {
  const _ThrowPower({required this.power});

  final double power;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).throwPower;
    return RotatedBox(
      quarterTurns: -1,
      child: SizedBox(
        width: GameSizes.powerBarLength,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HomeSizes.sectionGap,
          children: [
            ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppTextStyles.caption.copyWith(color: AppColors.white),
                ),
              ),
            ),
            LinearProgressIndicator(
              value: power,
              minHeight: GameSizes.powerBarThickness,
              color: AppColors.coral,
              backgroundColor: AppColors.white,
              borderRadius: BorderRadius.circular(GameSizes.powerBarThickness),
              semanticsLabel: label,
            ),
          ],
        ),
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !shown,
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: _revealDuration,
      child: AnimatedSlide(
        offset: shown ? Offset.zero : const Offset(0, _revealDrop),
        duration: _revealDuration,
        curve: Curves.easeOutBack,
        child: child,
      ),
    ),
  );
}

class _Throw extends StatelessWidget {
  const _Throw({
    required this.ball,
    required this.weight,
    required this.bumpers,
    required this.heroText,
    required this.onHeroShown,
  });

  final ThrownBall ball;
  final BallWeight weight;
  final bool bumpers;
  final String? heroText;
  final VoidCallback onHeroShown;

  Sound? get _callSound => switch (ball.call) {
    BallCall.strike => Sound.strike,
    BallCall.spare => Sound.spare,
    BallCall.gutter || BallCall.miss => Sound.noPins,
    BallCall.none => null,
  };

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioCubit>();
    final haptics = context.read<HapticsRepository>();
    final callSound = _callSound;
    return ThrowAnimation(
      standingPins: ball.standingBefore,
      knockedPins: ball.result.knockedPins,
      ballLine: ball.result.ballLine,
      weight: weight,
      bumpers: bumpers,
      heroText: heroText,
      onRelease: () {
        audio.play(Sound.throwRelease);
        audio.play(Sound.ballRoll);
      },
      onPinsReached: () {
        audio.stop(Sound.ballRoll);
        if (ball.result.knockedPins.isEmpty) return;
        audio.play(Sound.pinHit);
        unawaited(haptics.hitPins());
      },
      onHeroShown: () {
        if (callSound != null) audio.play(callSound);
        onHeroShown();
      },
    );
  }
}
