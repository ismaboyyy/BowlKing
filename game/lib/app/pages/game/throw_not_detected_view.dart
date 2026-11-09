import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/buzzing_phone.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/fit_content.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/glow_background.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/wave_text.dart';
import 'package:game/domain/entities/sound.dart';

class ThrowNotDetectedView extends StatefulWidget {
  const ThrowNotDetectedView({super.key});

  @override
  State<ThrowNotDetectedView> createState() => _ThrowNotDetectedViewState();
}

class _ThrowNotDetectedViewState extends State<ThrowNotDetectedView> {
  @override
  void initState() {
    super.initState();
    context.read<AudioCubit>().play(Sound.throwNotDetected);
  }

  void _retry() {
    context.read<AudioCubit>().play(Sound.buttonTap);
    context.read<GameCubit>().retryThrow();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      body: GlowBackground(
        pulsing: true,
        child: SafeArea(
          child: FitScreen(
            minHeight: HomeSizes.minHeight,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.all(HomeSizes.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: FitContent(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSizes.gapLarge),
                          // Phone buzzing with a question mark, as the throw was missed
                          const Center(child: BuzzingPhone()),
                          const SizedBox(height: AppSizes.gapLarge),
                          // Title telling the player the throw was missed, waving
                          WaveText(
                            text.notDetectedTitle,
                            style: AppTextStyles.title,
                            color: AppColors.yellow,
                            outlineColor: AppColors.ink,
                            outlineWidth: AppSizes.titleOutline,
                            shadowColor: AppColors.ink,
                            shadowOffset: AppSizes.textShadow,
                          ),
                          const SizedBox(height: AppSizes.gapSmall),
                          // Card with tips for a throw that is detected
                          CandyCard(
                            child: _Tips([
                              text.notDetectedTipSwing,
                              text.notDetectedTipStrong,
                              text.notDetectedTipTiming,
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.gapSmall),
                  // Button that goes back to Swing for another throw
                  PrimaryButton(label: text.tryAgain, onPressed: _retry),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips(this.tips);

  final List<String> tips;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, tip) in tips.indexed) ...[
        if (index > 0) const _DashedLine(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: GameSizes.tipRowGap),
          child: Row(
            spacing: GameSizes.tipRowGap,
            children: [
              _Badge(index + 1),
              Expanded(
                child: Text(
                  tip,
                  style: AppTextStyles.body.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

class _Badge extends StatelessWidget {
  const _Badge(this.number);

  final int number;

  @override
  Widget build(BuildContext context) => Container(
    width: GameSizes.tipBadge,
    height: GameSizes.tipBadge,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.yellow,
      border: Border.all(color: AppColors.ink, width: AppSizes.titleOutline),
    ),
    padding: const EdgeInsets.only(top: GameSizes.tipDigitDrop),
    child: Text(
      '$number',
      // Even leading, so the digit sits in the middle of the circle
      style: AppTextStyles.heading.copyWith(
        color: AppColors.ink,
        height: 1,
        leadingDistribution: TextLeadingDistribution.even,
      ),
    ),
  );
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) => const CustomPaint(
    size: Size(double.infinity, GameSizes.tipDashStroke),
    painter: _DashedLinePainter(),
  );
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.lilac
      ..strokeWidth = GameSizes.tipDashStroke;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += GameSizes.tipDash * 2) {
      canvas.drawLine(Offset(x, y), Offset(x + GameSizes.tipDash, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) => false;
}
