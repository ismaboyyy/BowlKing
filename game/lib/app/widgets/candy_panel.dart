import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';

const double _stripeWidth = 8;

/// The stripes are tilted 45°, so along the edge they are √2 times wider apart.
const double _stripeSpacing = _stripeWidth * 2 * sqrt2;

const Duration _stripeSlide = Duration(milliseconds: 2_000);

const double _shadowOpacity = 0.25;

class CandyPanel extends StatefulWidget {
  const CandyPanel({super.key, required this.child, this.moving = false});

  final Widget child;
  final bool moving;

  @override
  State<CandyPanel> createState() => _CandyPanelState();
}

class _CandyPanelState extends State<CandyPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: _stripeSlide,
  );

  @override
  void initState() {
    super.initState();
    if (widget.moving) _slide.repeat();
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.panelRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: _shadowOpacity),
            offset: AppSizes.panelShadow,
          ),
        ],
      ),
      child: CustomPaint(
        painter: _StripePainter(_slide),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.panelStripeWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.panelFill,
              borderRadius: BorderRadius.circular(
                AppSizes.panelRadius - AppSizes.panelStripeWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.panelPadding),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter(this.slide) : super(repaint: slide);

  /// 0 to 1 for one stripe pair of shift.
  final Animation<double> slide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(AppSizes.panelRadius),
      ),
    );
    canvas.drawPaint(Paint()..color = AppColors.white);
    final stripe = Paint()
      ..color = AppColors.coral
      ..strokeWidth = _stripeWidth;
    final shift = slide.value * _stripeSpacing;
    for (
      var x = -size.height - _stripeSpacing + shift;
      x < size.width;
      x += _stripeSpacing
    ) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => oldDelegate.slide != slide;
}
