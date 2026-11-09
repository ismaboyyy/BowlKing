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
    this.pulsing = true,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Grows and shrinks gently while enabled, to invite a tap.
  final bool pulsing;

  @override
  Widget build(BuildContext context) {
    final button = CandyControl(
      onPressed: onPressed,
      color: AppColors.teal500,
      borderColor: AppColors.darken(AppColors.teal500, HomeSizes.borderShade),
      height: HomeSizes.buttonHeight,
      glossy: true,
      child: Padding(
        padding: const EdgeInsets.only(top: HomeSizes.labelDrop),
        child: OutlinedText(
          label,
          style: AppTextStyles.button,
          color: AppColors.white,
          outlineColor: AppColors.darken(
            AppColors.teal500,
            HomeSizes.borderShade,
          ),
          outlineWidth: AppSizes.buttonOutline,
          shadowColor: AppColors.ink,
          shadowOffset: const Offset(0, HomeSizes.outlineWidth),
        ),
      ),
    );
    return pulsing && onPressed != null ? _Pulse(child: button) : button;
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});

  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: HomeSizes.pulseHalf,
  )..repeat(reverse: true);
  late final Animation<double> _scale = Tween(
    begin: 1.0,
    end: 1 + HomeSizes.pulseGrowth,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
