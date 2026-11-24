import 'package:flutter/material.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';

/// How long the bar takes to catch up with a new power.
const Duration powerFillDuration = Duration(milliseconds: 200);

/// How long the bar takes to fill from empty when it first shows.
const Duration powerRevealDuration = Duration(milliseconds: 700);

class PowerBar extends StatelessWidget {
  const PowerBar({
    super.key,
    required this.power,
    this.axis = Axis.vertical,
    this.fillsFromEmpty = false,
  });

  /// From 0 to 1.
  final double power;

  /// A horizontal bar takes the width its parent gives it.
  final Axis axis;

  /// Starts empty and fills up to [power], instead of showing it at once.
  final bool fillsFromEmpty;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).throwPower;
    final filled = power.clamp(0.0, 1.0);
    final horizontal = axis == Axis.horizontal;
    return Semantics(
      label: label,
      value: '${(filled * 100).round()}%',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: horizontal
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.end,
        spacing: horizontal ? GameSizes.powerBarLabelGap : HomeSizes.sectionGap,
        children: [
          // Label above the bar
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(color: AppColors.white),
              ),
            ),
          ),
          // Bar that fills with the swing power, from the bottom or the left
          TweenAnimationBuilder<double>(
            tween: Tween(begin: fillsFromEmpty ? 0 : null, end: filled),
            duration: fillsFromEmpty ? powerRevealDuration : powerFillDuration,
            curve: Curves.easeOut,
            builder: (context, shown, _) =>
                _Track(filled: shown, horizontal: horizontal),
          ),
        ],
      ),
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({required this.filled, required this.horizontal});

  final double filled;
  final bool horizontal;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: horizontal ? double.infinity : GameSizes.powerBarThickness,
    height: horizontal ? GameSizes.powerBarThickness : GameSizes.powerBarLength,
    child: DecoratedBox(
      key: const ValueKey('power-track'),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: GameSizes.powerBarTrackOpacity),
        borderRadius: BorderRadius.circular(HomeSizes.cardRadius),
        border: Border.all(
          color: AppColors.white,
          width: GameSizes.powerBarBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(GameSizes.powerBarBorder),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            HomeSizes.cardRadius - GameSizes.powerBarBorder,
          ),
          child: LayoutBuilder(
            builder: (context, box) => Align(
              alignment: horizontal
                  ? Alignment.centerLeft
                  : Alignment.bottomCenter,
              // Reveals the start of one fixed gradient, so the color at a
              // point does not change as the bar fills
              child: ClipRect(
                child: Align(
                  key: const ValueKey('power-fill'),
                  alignment: horizontal
                      ? Alignment.centerLeft
                      : Alignment.bottomCenter,
                  widthFactor: horizontal ? filled : null,
                  heightFactor: horizontal ? null : filled,
                  child: DecoratedBox(
                    key: const ValueKey('power-gradient'),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: horizontal
                            ? Alignment.centerLeft
                            : Alignment.bottomCenter,
                        end: horizontal
                            ? Alignment.centerRight
                            : Alignment.topCenter,
                        colors: const [AppColors.teal500, AppColors.coral],
                      ),
                    ),
                    child: SizedBox(width: box.maxWidth, height: box.maxHeight),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
