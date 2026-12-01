import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/game_sizes.dart';

class AimArrow extends StatelessWidget {
  const AimArrow({
    super.key,
    required this.angle,
    required this.ready,
    required this.label,
  });

  final double angle;
  final bool ready;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Visibility(
      visible: ready,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.bottomCenter,
        child: CustomPaint(
          size: GameSizes.liveAimSize,
          painter: const _ArrowPainter(),
        ),
      ),
    ),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final neck = size.height * GameSizes.liveAimNeck;
    final half = size.width * GameSizes.liveAimTail;
    final path = Path()
      ..moveTo(center, 0)
      ..lineTo(size.width, neck)
      ..lineTo(center + half, neck)
      ..lineTo(center + half, size.height)
      ..lineTo(center - half, size.height)
      ..lineTo(center - half, neck)
      ..lineTo(0, neck)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.coral);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = GameSizes.liveAimOutline,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => false;
}
