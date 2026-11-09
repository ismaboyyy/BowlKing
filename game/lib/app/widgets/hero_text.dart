import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/widgets/outlined_text.dart';

/// Each line of [text] shrinks on its own to fit the width.
class HeroText extends StatelessWidget {
  const HeroText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final line in text.split('\n'))
        OutlinedText(
          line,
          style: AppTextStyles.hero,
          color: AppColors.yellow,
          outlineColor: AppColors.ink,
          outlineWidth: AppSizes.heroOutline,
          shadowColor: AppColors.ink,
          shadowOffset: AppSizes.textShadow,
        ),
    ],
  );
}
