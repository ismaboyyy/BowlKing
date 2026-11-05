import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_control.dart';

final Animatable<double> _pop = TweenSequence([
  TweenSequenceItem(
    tween: Tween(
      begin: 1.0,
      end: 1 + HomeSizes.chipPopGrowth,
    ).chain(CurveTween(curve: Curves.easeOut)),
    weight: 1,
  ),
  TweenSequenceItem(
    tween: Tween(
      begin: 1 + HomeSizes.chipPopGrowth,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeIn)),
    weight: 1,
  ),
]);

class OptionChip extends StatefulWidget {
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
  State<OptionChip> createState() => _OptionChipState();
}

class _OptionChipState extends State<OptionChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: HomeSizes.chipPopDuration,
  );

  @override
  void didUpdateWidget(OptionChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _pop.animate(_controller),
    child: CandyControl(
      selected: widget.selected,
      label: widget.semanticLabel,
      onPressed: widget.onSelected,
      color: widget.selected
          ? AppColors.teal500
          : AppColors.lighten(AppColors.cardFill, HomeSizes.unselectedLight),
      borderColor: widget.selected
          ? AppColors.darken(AppColors.teal500, HomeSizes.borderShade)
          : AppColors.darken(AppColors.lilac, HomeSizes.borderShade),
      child: Text(
        widget.label,
        style: AppTextStyles.heading.copyWith(color: AppColors.ink),
        maxLines: 1,
      ),
    ),
  );
}
