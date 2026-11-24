import 'dart:ui';

import 'package:game/app/theme/app_colors.dart';
import 'package:game/domain/entities/pin_layout.dart';

const double _nearWidth = 0.86;

const double _farWidth = 0.34;

const double _borderWidth = 0.045;

const int _boardCount = 18;

const double _headPinAlong = 0.80;

const double _rowAlong = 0.035;

const double _pinHeight = 0.36;

const double _ballDiameter = 0.22;

/// Fraction of the lane width each bumper covers.
const double _bumperWidth = 0.05;

const double _bumperOutline = 0.006;

class LaneDrawing {
  LaneDrawing(this.size);

  final Size size;

  double widthAt(double along) =>
      size.width * lerpDouble(_nearWidth, _farWidth, along)!;

  Offset project(double across, double along) {
    final width = widthAt(along);
    return Offset(
      (size.width - width) / 2 + across * width,
      size.height * (1 - along),
    );
  }

  double acrossOf(PinSpot spot) => 0.5 + spot.x / laneWidthInPinSpacings;

  double alongOf(PinSpot spot) => alongOfRow(spot.row);

  double alongOfRow(int row) => _headPinAlong + row * _rowAlong;

  void paintLane(Canvas canvas) {
    final surface = _trapezoid(0);
    // Edge around the lane
    canvas.drawPath(_trapezoid(_borderWidth), Paint()..color = AppColors.ink);
    // Lane surface where the ball rolls
    canvas.drawPath(
      surface,
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          Offset(size.width, 0),
          [
            AppColors.yellow,
            AppColors.lighten(AppColors.yellow, 0.6),
            AppColors.yellow,
          ],
          [0.2, 0.5, 0.8],
        ),
    );
    // Lines between the lane boards, narrowing toward the pins
    final board = Paint()
      ..color = AppColors.darken(AppColors.yellow, 0.1)
      ..strokeWidth = size.width * 0.003;
    for (var i = 1; i < _boardCount; i++) {
      final across = i / _boardCount;
      canvas.drawLine(project(across, 0), project(across, 1), board);
    }
  }

  void paintPinSpot(Canvas canvas, PinSpot spot) {
    final along = alongOf(spot);
    final width = widthAt(along) * _pinHeight * 0.3;
    canvas.drawOval(
      Rect.fromCenter(
        center: project(acrossOf(spot), along),
        width: width,
        height: width * 0.35,
      ),
      Paint()
        ..color = AppColors.darken(
          AppColors.yellow,
          0.4,
        ).withValues(alpha: 0.5),
    );
  }

  void paintPin(
    Canvas canvas,
    PinSpot spot, {
    double angle = 0,
    double shift = 0,
    double lift = 0,
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    final along = alongOf(spot);
    final height = widthAt(along) * _pinHeight;
    final base = project(acrossOf(spot), along);

    canvas.save();
    canvas.translate(base.dx + shift * height, base.dy - lift * height);
    canvas.rotate(angle);
    canvas.scale(height);
    if (opacity < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = AppColors.black.withValues(alpha: opacity),
      );
    }
    // Pin body
    canvas.drawPath(
      _pinShape,
      Paint()
        ..shader = Gradient.linear(
          const Offset(-0.17, 0),
          const Offset(0.17, 0),
          [
            AppColors.white,
            AppColors.white,
            AppColors.darken(AppColors.white, 0.12),
          ],
          [0, 0.45, 1],
        ),
    );
    // Stripe around the pin neck, kept inside the pin
    canvas.save();
    canvas.clipPath(_pinShape);
    canvas.drawRect(
      const Rect.fromLTRB(-0.2, -0.665, 0.2, -0.62),
      Paint()..color = AppColors.coral,
    );
    canvas.restore();
    // Pin outline
    canvas.drawPath(
      _pinShape,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.03,
    );
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  void paintBall(
    Canvas canvas, {
    required double across,
    required double along,
    Color color = AppColors.ballMedium,
    double turn = 0,
    double scale = 1,
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    final radius = widthAt(along) * _ballDiameter / 2 * scale;
    final ground = project(across, along);
    final center = Offset(ground.dx, ground.dy - radius);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius);
    if (opacity < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = AppColors.black.withValues(alpha: opacity),
      );
    }
    paintBallBody(canvas, color);
    // Finger holes, turning as the ball rolls
    canvas.rotate(turn);
    final hole = Paint()..color = AppColors.ink;
    canvas.drawCircle(const Offset(-0.26, 0.2), 0.11, hole);
    canvas.drawCircle(const Offset(-0.06, 0.08), 0.11, hole);
    canvas.drawCircle(const Offset(-0.1, 0.32), 0.11, hole);
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  /// The shaded ball, without its holes, as a circle of radius 1 at the origin.
  static void paintBallBody(Canvas canvas, Color color) => canvas.drawCircle(
    Offset.zero,
    1,
    Paint()
      ..shader = Gradient.radial(
        const Offset(0.25, 0.25),
        1.2,
        [AppColors.lighten(color, 0.7), color, AppColors.darken(color, 0.15)],
        [0, 0.4, 1],
      ),
  );

  /// A bumper rail along the whole length of one edge of the lane.
  Path bumper({required bool left}) {
    final outer = left ? 0.0 : 1.0;
    final inner = left ? _bumperWidth : 1 - _bumperWidth;
    return Path()
      ..moveTo(project(outer, 0).dx, project(outer, 0).dy)
      ..lineTo(project(outer, 1).dx, project(outer, 1).dy)
      ..lineTo(project(inner, 1).dx, project(inner, 1).dy)
      ..lineTo(project(inner, 0).dx, project(inner, 0).dy)
      ..close();
  }

  void paintBumpers(Canvas canvas) {
    final outline = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * _bumperOutline;
    final fill = Paint()..color = AppColors.white;
    // Cuts the outline at the ends of the lane, so the white ends level with it
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final left in [true, false]) {
      final rail = bumper(left: left);
      canvas.drawPath(rail, outline);
      canvas.drawPath(rail, fill);
    }
    canvas.restore();
  }

  Path _trapezoid(double border) {
    final near = widthAt(0) * border;
    final far = widthAt(1) * border;
    return Path()
      ..moveTo(project(0, 0).dx - near, size.height)
      ..lineTo(project(0, 1).dx - far, 0)
      ..lineTo(project(1, 1).dx + far, 0)
      ..lineTo(project(1, 0).dx + near, size.height)
      ..close();
  }
}

final Path _pinShape = Path()
  ..moveTo(-0.08, 0)
  ..cubicTo(-0.19, -0.10, -0.19, -0.40, -0.065, -0.64)
  ..cubicTo(-0.04, -0.70, -0.10, -0.76, -0.09, -0.86)
  ..cubicTo(-0.085, -1.01, 0.085, -1.01, 0.09, -0.86)
  ..cubicTo(0.10, -0.76, 0.04, -0.70, 0.065, -0.64)
  ..cubicTo(0.19, -0.40, 0.19, -0.10, 0.08, 0)
  ..close();
