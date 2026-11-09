import 'package:flutter/material.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/tap_feedback.dart';

class LaneGuidesToggle extends StatelessWidget {
  const LaneGuidesToggle({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    toggled: value,
    child: SizedBox(
      width: HomeSizes.toggleWidth,
      height: HomeSizes.tapTarget,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HomeSizes.radius),
          ),
        ),
        onPressed: () {
          playTapFeedback(context);
          onChanged();
        },
        // Track that shows whether the guides are on
        child: Container(
          height: HomeSizes.toggleHeight,
          padding: const EdgeInsets.all(HomeSizes.toggleInset),
          decoration: BoxDecoration(
            color: value ? AppColors.teal500 : AppColors.lilac,
            borderRadius: BorderRadius.circular(HomeSizes.radius),
            border: Border.all(color: AppColors.ink, width: HomeSizes.border),
          ),
          // Thumb sliding to the right when on, to the left when off
          child: AnimatedAlign(
            duration: HomeSizes.toggleDuration,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: HomeSizes.toggleThumb,
              height: HomeSizes.toggleThumb,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.ink,
                  width: HomeSizes.border,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
