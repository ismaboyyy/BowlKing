import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:game/app/widgets/lane_drawing.dart';
import 'package:game/domain/entities/pin_layout.dart';

class LaneView extends StatelessWidget {
  const LaneView({super.key, required this.pins});

  final List<PinSpot> pins;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(painter: _LanePainter(pins), size: Size.infinite),
  );
}

class _LanePainter extends CustomPainter {
  const _LanePainter(this.pins);

  final List<PinSpot> pins;

  @override
  void paint(Canvas canvas, Size size) {
    final drawing = LaneDrawing(size);
    drawing.paintLane(canvas);
    for (final spot in pins) {
      drawing.paintPinSpot(canvas, spot);
    }
    // Pins from the back row to the front, so the nearer ones hide the farther
    for (final spot in pins.reversed) {
      drawing.paintPin(canvas, spot);
    }
  }

  @override
  bool shouldRepaint(_LanePainter oldDelegate) =>
      !listEquals(pins, oldDelegate.pins);
}
