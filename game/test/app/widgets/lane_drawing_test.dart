import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/widgets/lane_drawing.dart';

const Size _lane = Size(400, 600);

void main() {
  group('LaneDrawing bumpers', () {
    final drawing = LaneDrawing(_lane);

    test('the left bumper hugs the left edge of the lane', () {
      final bounds = drawing.bumper(left: true).getBounds();

      expect(bounds.left, closeTo(drawing.project(0, 0).dx, 0.01));
      expect(bounds.right, lessThan(_lane.width / 2));
      expect(bounds.bottom, _lane.height);
    });

    test('the right bumper mirrors the left one', () {
      final left = drawing.bumper(left: true).getBounds();
      final right = drawing.bumper(left: false).getBounds();

      expect(right.right, closeTo(drawing.project(1, 0).dx, 0.01));
      expect(right.left, greaterThan(_lane.width / 2));
      expect(right.width, closeTo(left.width, 0.01));
    });

    test('both bumpers run the full length of the lane', () {
      for (final left in [true, false]) {
        final bounds = drawing.bumper(left: left).getBounds();
        expect(bounds.top, 0);
        expect(bounds.bottom, _lane.height);
      }
    });
  });
}
