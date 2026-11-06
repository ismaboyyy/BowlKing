import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/home_sizes.dart';

const double _stripePair = HomeSizes.stripeWidth * 2;

const Duration _stripeSlide = Duration(milliseconds: 2_000);

class CandyCard extends StatefulWidget {
  const CandyCard({
    super.key,
    required this.child,
    this.moving = true,
    this.padding = HomeSizes.pagePadding,
  });

  final Widget child;
  final bool moving;
  final double padding;

  @override
  State<CandyCard> createState() => _CandyCardState();
}

class _CandyCardState extends State<CandyCard>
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
      // Striped border around the card, sliding when moving is on
      child: CustomPaint(
        painter: _StripePainter(_slide),
        child: Padding(
          padding: const EdgeInsets.all(HomeSizes.cardBorder),
          // Card background behind the content
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.cardFill,
              borderRadius: BorderRadius.circular(
                HomeSizes.cardRadius - HomeSizes.cardBorder,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(widget.padding),
              child: widget.child,
            ),
          ),
        ),
      ),
    ),
  );
}

class _StripePainter extends CustomPainter {
  _StripePainter(this.slide) : super(repaint: slide);

  /// 0 to 1 for one stripe pair of shift.
  final Animation<double> slide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.coral);
    final stripe = Paint()
      ..color = AppColors.white
      ..strokeWidth = HomeSizes.stripeWidth;
    final shift = slide.value * _stripePair;
    for (
      var x = -size.height - _stripePair + shift;
      x < size.width;
      x += _stripePair
    ) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => oldDelegate.slide != slide;
}
