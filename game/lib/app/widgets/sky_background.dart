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
    final paint = Paint()
      ..color = AppColors.white.withValues(alpha: HomeSizes.cloudOpacity);
    final width = HomeSizes.cloudWidth * scale;
    final height = HomeSizes.cloudHeight * scale;
    // Main part of the cloud
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        position & Size(width, height),
        Radius.circular(height),
      ),
      paint,
    );
    // Smaller puff on its right
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (position +
                Offset(
                  width * HomeSizes.cloudRight,
                  height * HomeSizes.cloudTop,
                )) &
            Size(width * HomeSizes.cloudSideScale, height),
        Radius.circular(height),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) =>
      animation != oldDelegate.animation;
}
