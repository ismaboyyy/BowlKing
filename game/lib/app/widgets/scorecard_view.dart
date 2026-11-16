import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/domain/entities/scorecard.dart';

final TextStyle _cellText = AppTextStyles.heading.copyWith(
  fontSize: AppTextStyles.caption.fontSize,
  color: AppColors.ink,
);

class ScorecardView extends StatelessWidget {
  const ScorecardView({super.key, required this.scorecard, this.framed = true});

  final Scorecard scorecard;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final frames = scorecard.frames;
    final totals = scorecard.runningTotals;
    final row = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: GameSizes.cellGap,
        children: [
          for (var i = 0; i < frames.length; i++)
            _FrameCell(
              key: ValueKey('frame-$i'),
              number: i + 1,
              marks: frames[i].marks.join(),
              total: totals[i],
              isLast: frames[i].isLast,
              isCurrent: !scorecard.isOver && i == scorecard.currentFrame,
              isPlayed: frames[i].balls.isNotEmpty,
            ),
        ],
      ),
    );
    return framed
        ? CandyCard(padding: GameSizes.scorecardPadding, child: row)
        : row;
  }
}

class _FrameCell extends StatelessWidget {
  const _FrameCell({
    super.key,
    required this.number,
    required this.marks,
    required this.total,
    required this.isLast,
    required this.isCurrent,
    required this.isPlayed,
  });

  final int number;
  final String marks;
  final int? total;
  final bool isLast;
  final bool isCurrent;
  final bool isPlayed;

  @override
  Widget build(BuildContext context) => Container(
    width: isLast ? GameSizes.lastCellWidth : GameSizes.cellWidth,
    height: GameSizes.cellHeight,
    decoration: BoxDecoration(
      color: isCurrent
          ? AppColors.yellow
          : isPlayed
          ? AppColors.white
          : AppColors.lighten(AppColors.cardFill, GameSizes.paleCell),
      borderRadius: BorderRadius.circular(GameSizes.cellRadius),
    ),
    padding: const EdgeInsets.symmetric(vertical: GameSizes.cellGap),
    child: isPlayed
        // Played frame with the ball marks on top and the total below once final
        ? Column(
            children: [_CellLine(marks), _CellLine(total?.toString() ?? '')],
          )
        // Frame not played yet, showing only its number
        : Padding(
            padding: const EdgeInsets.only(top: GameSizes.frameNumberDrop),
            child: Center(
              child: Text(
                '$number',
                style: _cellText.copyWith(
                  color: isCurrent
                      ? AppColors.ink
                      : AppColors.ink.withValues(
                          alpha: GameSizes.frameNumberOpacity,
                        ),
                ),
              ),
            ),
          ),
  );
}

class _CellLine extends StatelessWidget {
  const _CellLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Expanded(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: _cellText, maxLines: 1),
    ),
  );
}
