import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/outlined_text.dart';

class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: HomeSizes.controlHeight,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.lighten(AppColors.teal700, HomeSizes.selectedLight),
          AppColors.teal700,
        ],
      ),
      borderRadius: BorderRadius.circular(HomeSizes.radius),
      border: Border.all(color: AppColors.ink, width: HomeSizes.border),
      boxShadow: const [
        BoxShadow(color: AppColors.ink, offset: Offset(0, HomeSizes.shadow)),
      ],
    ),
    padding: const EdgeInsets.only(
      left: HomeSizes.gap,
      right: HomeSizes.gap,
      top: HomeSizes.chipLabelDrop,
    ),
    child: Center(
      widthFactor: 1,
      child: OutlinedText(
        label,
        style: AppTextStyles.heading,
        color: AppColors.white,
        outlineColor: AppColors.teal700,
        outlineWidth: HomeSizes.outlineWidth,
      ),
    ),
  );
}
