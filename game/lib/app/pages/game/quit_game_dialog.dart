import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/domain/entities/sound.dart';

/// Asks before leaving a started game.
Future<bool> askToQuitGame(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      barrierColor: AppColors.ink.withValues(alpha: GameSizes.dimOpacity),
      builder: (_) => const QuitGameDialog(),
    ) ??
    false;

class QuitGameDialog extends StatelessWidget {
  const QuitGameDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final audio = context.read<AudioCubit>();
    void close({required bool quit}) {
      audio.play(Sound.buttonTap);
      Navigator.of(context).pop(quit);
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(HomeSizes.pagePadding),
        child: CandyCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HomeSizes.sectionGap,
            children: [
              Text(
                text.quitTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.dialogTitle.copyWith(color: AppColors.ink),
              ),
              Text(
                text.quitMessage,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.ink),
              ),
              PrimaryButton(
                label: text.keepPlaying,
                onPressed: () => close(quit: false),
              ),
              SecondaryButton(
                label: text.home,
                onPressed: () => close(quit: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
