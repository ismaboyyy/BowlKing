import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/home_sizes.dart';

class CandyCard extends StatelessWidget {
  const CandyCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(HomeSizes.cardRadius),
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: HomeSizes.cardShadowOpacity),
          offset: const Offset(0, HomeSizes.cardShadow),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(HomeSizes.cardRadius),
      child: CustomPaint(
        painter: const _StripePainter(),
        child: Padding(
          padding: const EdgeInsets.all(HomeSizes.cardBorder),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.cardFill,
              borderRadius: BorderRadius.circular(
                HomeSizes.cardRadius - HomeSizes.cardBorder,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(HomeSizes.pagePadding),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

class _StripePainter extends CustomPainter {
  const _StripePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.coral);
    final stripe = Paint()
      ..color = AppColors.white
      ..strokeWidth = HomeSizes.stripeWidth;
    for (var x = -size.height; x < size.width; x += HomeSizes.stripeWidth * 2) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => false;
}
