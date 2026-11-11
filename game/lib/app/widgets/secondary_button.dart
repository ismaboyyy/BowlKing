import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_control.dart';
import 'package:game/app/widgets/outlined_text.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final border = AppColors.darken(AppColors.coral, HomeSizes.borderShade);
    return CandyControl(
      onPressed: onPressed,
      color: AppColors.coral,
      borderColor: border,
      height: HomeSizes.buttonHeight,
      glossy: true,
      child: Padding(
        padding: const EdgeInsets.only(top: HomeSizes.labelDrop),
        child: OutlinedText(
          label,
          style: AppTextStyles.button,
          color: AppColors.white,
          outlineColor: border,
          outlineWidth: AppSizes.buttonOutline,
          shadowColor: AppColors.ink,
          shadowOffset: const Offset(0, HomeSizes.outlineWidth),
        ),
      ),
    );
  }
}
