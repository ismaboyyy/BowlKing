import 'dart:ui';

import 'package:game/app/theme/app_colors.dart';

const double _border = 4;
const double _bodyRadius = 18;
const double _screenInset = 11;
const double _screenRadius = 10;

const double _screenLightness = 0.4;
const double _screenShade = 0.06;

class PhoneDrawing {
  const PhoneDrawing(this.size);

  final Size size;

  /// Returns the screen, where a page draws what the phone shows.
  Rect paintPhone(Canvas canvas) {
    final outline = Offset.zero & size;
    // Outer edge of the phone
    canvas.drawRRect(
      RRect.fromRectAndRadius(outline, const Radius.circular(_bodyRadius)),
      Paint()..color = AppColors.white,
    );
    // Phone body inside the edge
    final body = outline.deflate(_border);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        body,
        const Radius.circular(_bodyRadius - _border),
      ),
      Paint()
        ..shader = Gradient.linear(body.topCenter, body.bottomCenter, [
          AppColors.teal700,
          AppColors.ink,
        ]),
    );
    // Phone screen
    final screen = outline.deflate(_screenInset);
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(_screenRadius)),
      Paint()
        ..shader = Gradient.linear(screen.topCenter, screen.bottomCenter, [
          AppColors.lighten(AppColors.yellow, _screenLightness),
          AppColors.darken(AppColors.yellow, _screenShade),
        ]),
    );
    return screen;
  }
}
