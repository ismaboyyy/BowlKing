import 'package:flutter/widgets.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/lane_drawing.dart';
import 'package:game/domain/entities/pin_layout.dart';

class LaneView extends StatelessWidget {
  const LaneView({super.key, required this.pins, required this.laneGuides});

  final PinLayout pins;
  final bool laneGuides;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _LanePainter(pins, laneGuides),
      size: Size.infinite,
    ),
  );
}

class _LanePainter extends CustomPainter {
  const _LanePainter(this.pins, this.laneGuides);

  final PinLayout pins;
  final bool laneGuides;

  @override
  void paint(Canvas canvas, Size size) {
    final drawing = LaneDrawing(size);
    drawing.paintLane(canvas);
    if (laneGuides) drawing.paintBumpers(canvas);
    // Pins from the back row to the front, spread and enlarged to read on a phone
    final spots = pins.spots.reversed;
    for (final spot in spots) {
      final base = drawing.project(
        drawing.acrossOf(spot),
        drawing.alongOf(spot),
      );
      final across =
          size.width / 2 + (base.dx - size.width / 2) * HomeSizes.pinSpread;
      canvas.save();
      canvas.translate(across, base.dy);
      canvas.scale(HomeSizes.pinScale);
      canvas.translate(-base.dx, -base.dy);
      drawing.paintPinSpot(canvas, spot);
      drawing.paintPin(canvas, spot);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LanePainter oldDelegate) =>
      pins != oldDelegate.pins || laneGuides != oldDelegate.laneGuides;
}
