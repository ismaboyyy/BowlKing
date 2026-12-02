import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/app/widgets/wave_text.dart';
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
    return BlocSelector<GameCubit, GameState, (bool, bool)>(
      selector: (state) => (state.aimReady, state.aimConfirmed),
      builder: (context, aim) => CandyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: HomeSizes.sectionGap,
          children: [
            // Title that waves while calibrating, then asks to aim and swing
            _SwingTitle(ready: aim.$1, confirmed: aim.$2),
            // Short instruction for the current step
            Text(
              aim.$2
                  ? text.swingMessage
                  : aim.$1
                  ? text.aimInstructions
                  : text.aimCalibrating,
              style: AppTextStyles.body.copyWith(color: AppColors.ink),
            ),
            // Button that locks the aim once the arrow is ready
            if (aim.$1 && !aim.$2)
              PrimaryButton(
                key: const ValueKey('confirm-aim'),
                label: text.confirmAim,
                onPressed: context.read<GameCubit>().confirmAim,
              ),
            // Button that cancels the throw
            SecondaryButton(label: text.cancel, onPressed: _cancel),
          ],
        ),
      ),
    );
  }
}

class _SwingTitle extends StatelessWidget {
  const _SwingTitle({required this.ready, required this.confirmed});

  final bool ready;
  final bool confirmed;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final title = confirmed
        ? text.aimLocked
        : ready
        ? text.aimReady
        : text.aimCalibrationTitle;
    return Semantics(
      container: true,
      liveRegion: true,
      label: title,
      excludeSemantics: true,
      child: ready
          ? Text(
              title,
              style: AppTextStyles.heading.copyWith(color: AppColors.ink),
            )
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: WaveText(
                title,
                delay: Duration.zero,
                style: AppTextStyles.heading,
                color: AppColors.ink,
                outlineColor: AppColors.ink,
                outlineWidth: 0,
              ),
            ),
    );
  }
}
