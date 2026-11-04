import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_control.dart';

class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => CandyControl(
    selected: selected,
    label: semanticLabel,
    onPressed: onSelected,
    color: selected
        ? AppColors.teal500
        : AppColors.lighten(AppColors.panelFill, HomeSizes.unselectedLight),
    borderColor: selected
        ? AppColors.darken(AppColors.teal500, HomeSizes.borderShade)
        : AppColors.darken(AppColors.lilac, HomeSizes.borderShade),
    child: Text(
      label,
      style: AppTextStyles.heading.copyWith(color: AppColors.ink),
      maxLines: 1,
    ),
  );
}
