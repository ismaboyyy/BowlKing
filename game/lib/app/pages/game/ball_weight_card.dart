import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/ball_style.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/lane_drawing.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/sound.dart';

class BallWeightCard extends StatelessWidget {
  const BallWeightCard({super.key, required this.weight});

  final BallWeight weight;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cubit = context.read<GameCubit>();
    final audio = context.read<AudioCubit>();
    return CandyCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text.ballWeight,
            style: AppTextStyles.heading.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: HomeSizes.gap),
          // One chip per ball weight, each with a small ball beside its name
          _WeightChips(selected: weight),
          const SizedBox(height: HomeSizes.gap),
          // Short text under the chips that changes with the selected weight
          Text(
            switch (weight) {
              BallWeight.light => text.ballLightInfo,
              BallWeight.medium => text.ballMediumInfo,
              BallWeight.heavy => text.ballHeavyInfo,
            },
            style: AppTextStyles.body.copyWith(
              color: AppColors.ink,
              fontSize: GameSizes.weightInfoSize,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: HomeSizes.sectionGap),
          Text(
            text.swingGrip,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: HomeSizes.gap),
          // Button that throws the ball with the selected weight
          PrimaryButton(
            label: text.throwBall,
            onPressed: () {
              audio.play(Sound.buttonTap);
              cubit.throwBall();
            },
          ),
        ],
      ),
    );
  }
}

class _WeightChips extends StatelessWidget {
  const _WeightChips({required this.selected});

  final BallWeight selected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cubit = context.read<GameCubit>();
    final audio = context.read<AudioCubit>();
    return Row(
      spacing: HomeSizes.gap,
      children: [
        for (final option in BallWeight.values)
          Expanded(
            child: OptionChip(
              key: ValueKey('weight-${option.name}'),
              label: switch (option) {
                BallWeight.light => text.ballLight,
                BallWeight.medium => text.ballMedium,
                BallWeight.heavy => text.ballHeavy,
              },
              selected: option == selected,
              style: AppTextStyles.caption,
              leading: _BallDot(option),
              onSelected: () {
                audio.play(Sound.chipSelect);
                cubit.selectWeight(option);
              },
            ),
          ),
      ],
    );
  }
}

class _BallDot extends StatelessWidget {
  const _BallDot(this.weight);

  final BallWeight weight;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(GameSizes.ballDot * weight.size),
    painter: _BallDotPainter(weight.color),
  );
}

class _BallDotPainter extends CustomPainter {
  const _BallDotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 2);
    LaneDrawing.paintBallBody(canvas, color);
  }

  @override
  bool shouldRepaint(_BallDotPainter oldDelegate) => color != oldDelegate.color;
}
