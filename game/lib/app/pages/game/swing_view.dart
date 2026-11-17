import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/theme/game_sizes.dart';

import 'dart:math';

import 'package:game/app/widgets/aim_arrow.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/glow_background.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/outlined_text.dart';
import 'package:game/domain/entities/sound.dart';

class SwingView extends StatefulWidget {
  const SwingView({super.key});

  @override
  State<SwingView> createState() => _SwingViewState();
}

class _SwingViewState extends State<SwingView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    context.read<AudioCubit>().play(Sound.swingStart);
    _lifecycle = AppLifecycleListener(
      onHide: context.read<GameCubit>().cancelThrow,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _cancel() {
    context.read<AudioCubit>().play(Sound.swingCancel);
    context.read<GameCubit>().cancelThrow();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: FitScreen(
            minHeight: HomeSizes.minHeight,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.all(HomeSizes.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSizes.gapLarge),
                  // Live heading above the instructions, centered before each throw
                  const Expanded(child: Center(child: _LiveAim())),
                  // Grip and swing instructions above the cancel button
                  CandyCard(
                    child: Text(
                      text.swingMessage,
                      style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(height: AppSizes.gapLarge),
                  PrimaryButton(
                    label: text.cancel,
                    pulsing: false,
                    onPressed: _cancel,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveAim extends StatelessWidget {
  const _LiveAim();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<GameCubit, GameState, (double, bool)>(
        selector: (state) => (state.aimAngle, state.aimReady),
        builder: (context, aim) {
          final text = AppLocalizations.of(context);
          final degrees = (aim.$1 * 180 / pi).round();
          final direction = degrees == 0
              ? text.aimCenter
              : degrees < 0
              ? text.aimLeft(-degrees)
              : text.aimRight(degrees);
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: GameSizes.liveAimContentWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AimArrow(
                    angle: aim.$1,
                    ready: aim.$2,
                    label: aim.$2 ? direction : text.aimCalibrating,
                  ),
                  const SizedBox(height: AppSizes.gapLarge),
                  OutlinedText(
                    aim.$2 ? text.aimReady : text.aimCalibrating,
                    style: AppTextStyles.title,
                    color: AppColors.yellow,
                    outlineColor: AppColors.ink,
                    outlineWidth: AppSizes.titleOutline,
                    maxLines: null,
                  ),
                ],
              ),
            ),
          );
        },
      );
}
