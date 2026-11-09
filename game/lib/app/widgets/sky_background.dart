import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/home_sizes.dart';

class SkyBackground extends StatefulWidget {
  const SkyBackground({super.key, required this.child});

  final Widget child;

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: HomeSizes.cloudCycle,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Sky, clouds and hills behind the screen content
      RepaintBoundary(child: CustomPaint(painter: _SkyPainter(_controller))),
      widget.child,
    ],
  );
}

/// Each puff as (x, y, radius), in fractions of the cloud's box.
const List<(double, double, double)> _puffs = [
  (0.17, 0.57, 0.17),
  (0.83, 0.57, 0.17),
  (0.36, 0.29, 0.18),
  (0.63, 0.34, 0.17),
  (0.34, 0.79, 0.13),
  (0.62, 0.77, 0.15),
];

/// The middle of the cloud, filled so no gap shows between the puffs.
const double _coreLeft = 0.2;
const double _coreTop = 0.35;
const double _coreBottom = 0.8;

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    // Sky filling the whole screen
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.teal700, AppColors.teal500],
        ).createShader(Offset.zero & size),
    );
    // Clouds drifting across, each at its own speed and height
    final elapsed = animation.value * HomeSizes.cloudCycle.inMilliseconds;
    final scale = size.width / HomeSizes.cloudReferenceWidth;
    for (var i = 0; i < HomeSizes.cloudDurations.length; i++) {
      final progress =
          ((elapsed + HomeSizes.cloudOffsets[i]) /
              HomeSizes.cloudDurations[i]) %
          1;
      _paintCloud(
        canvas,
        Offset(
          (HomeSizes.cloudStart + progress * HomeSizes.cloudTravel) * scale,
          size.height * HomeSizes.cloudTops[i],
        ),
        scale,
      );
    }
    // Front hill along the bottom of the screen
    final hill = Path()
      ..moveTo(0, size.height * HomeSizes.hillTop)
      ..quadraticBezierTo(
        size.width * HomeSizes.hillCenter,
        size.height * HomeSizes.hillShoulder,
        size.width,
        size.height * HomeSizes.hillDip,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = AppColors.lilac);
    // Same hill again, shifted right and down, so it reads as a second hill
    canvas.save();
    canvas.translate(
      size.width * HomeSizes.hillCenter,
      size.height * (HomeSizes.hillDip - HomeSizes.hillTop),
    );
    canvas.drawPath(
      hill,
      Paint()..color = AppColors.darken(AppColors.lilac, HomeSizes.hillShade),
    );
    canvas.restore();
  }

  void _paintCloud(Canvas canvas, Offset position, double scale) {
    final width = HomeSizes.cloudWidth * scale;
    final height = HomeSizes.cloudHeight * scale;
    // Round puffs joined into one shape, so the see-through white stays even
    // where they overlap
    final cloud = Path()
      ..addRect(
        Rect.fromLTRB(
          position.dx + width * _coreLeft,
          position.dy + height * _coreTop,
          position.dx + width * (1 - _coreLeft),
          position.dy + height * _coreBottom,
        ),
      );
    for (final (x, y, radius) in _puffs) {
      cloud.addOval(
        Rect.fromCircle(
          center: position + Offset(width * x, height * y),
          radius: width * radius,
        ),
      );
    }
    canvas.drawPath(
      cloud,
      Paint()
        ..color = AppColors.white.withValues(alpha: HomeSizes.cloudOpacity),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) =>
      animation != oldDelegate.animation;
}
