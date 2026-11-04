import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_control.dart';
import 'package:game/app/widgets/outlined_text.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CandyControl(
    onPressed: onPressed,
    color: AppColors.teal500,
    borderColor: AppColors.darken(AppColors.teal500, HomeSizes.borderShade),
    height: HomeSizes.buttonHeight,
    glossy: true,
    child: OutlinedText(
      label,
      style: AppTextStyles.button,
      color: AppColors.white,
      outlineColor: AppColors.darken(AppColors.teal500, HomeSizes.borderShade),
      outlineWidth: AppSizes.buttonOutline,
      shadowColor: AppColors.ink,
      shadowOffset: const Offset(0, HomeSizes.outlineWidth),
    ),
  );
}
