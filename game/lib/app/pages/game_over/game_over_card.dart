import 'package:flutter/widgets.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_over_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/outlined_text.dart';
import 'package:game/app/widgets/scorecard_view.dart';
import 'package:game/domain/entities/game_result.dart';

class GameOverCard extends StatelessWidget {
  const GameOverCard({
    super.key,
    required this.result,
    required this.newHighScore,
  });

  final GameResult result;
  final bool newHighScore;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return CandyCard(
      padding: GameOverSizes.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Final score at the top of the results card
          Text(
            text.finalScore.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: GameOverSizes.scoreGap),
          OutlinedText(
            text.optionNumber(result.finalScore),
            style: AppTextStyles.scoreXL.copyWith(
              height: GameOverSizes.scoreLineHeight,
            ),
            color: AppColors.yellow,
            outlineColor: AppColors.ink,
            outlineWidth: AppSizes.heroOutline,
            shadowColor: AppColors.ink,
            shadowOffset: AppSizes.textShadow,
          ),
          const SizedBox(height: GameOverSizes.recordGap),
          // Record badge above the completed scorecard when the score was saved
          if (newHighScore) ...[
            Center(
              child: Transform.rotate(
                angle: GameOverSizes.recordTilt,
                child: InfoChip(label: text.newHighScore),
              ),
            ),
            const SizedBox(height: GameOverSizes.recordGap),
          ],
          ScorecardView(scorecard: result.scorecard, framed: false),
        ],
      ),
    );
  }
}
