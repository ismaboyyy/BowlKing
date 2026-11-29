import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/widgets/lane_drawing.dart';

const Size _lane = Size(400, 600);

/// Empty rows above the lane, to see anything drawn past its top edge.
const int _headroom = 20;

final LaneDrawing _drawing = LaneDrawing(_lane);

Future<ByteData> _paintAbove(WidgetTester tester) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..translate(0, _headroom.toDouble());
  _drawing.paintLane(canvas);
  _drawing.paintBumpers(canvas);
  final picture = recorder.endRecording();
  final bytes = await tester.runAsync(() async {
    final image = await picture.toImage(
      _lane.width.toInt(),
      _lane.height.toInt() + _headroom,
    );
    return image.toByteData();
  });
  return bytes!;
}

void main() {
  group('LaneDrawing bumpers', () {
    test('the left bumper hugs the left edge of the lane', () {
      final bounds = _drawing.bumper(left: true).getBounds();

      expect(bounds.left, closeTo(_drawing.project(0, 0).dx, 0.01));
      expect(bounds.right, lessThan(_lane.width / 2));
      expect(bounds.bottom, _lane.height);
    });

    test('the right bumper mirrors the left one', () {
      final left = _drawing.bumper(left: true).getBounds();
      final right = _drawing.bumper(left: false).getBounds();

      expect(right.right, closeTo(_drawing.project(1, 0).dx, 0.01));
      expect(right.left, greaterThan(_lane.width / 2));
      expect(right.width, closeTo(left.width, 0.01));
    });

    test('both bumpers run the full length of the lane', () {
      for (final left in [true, false]) {
        final bounds = _drawing.bumper(left: left).getBounds();
        expect(bounds.top, 0);
        expect(bounds.bottom, _lane.height);
      }
    });

    testWidgets('the painted bumpers end level with the lane', (tester) async {
      final pixels = await _paintAbove(tester);

      for (var y = 0; y < _headroom; y++) {
        for (var x = 0; x < _lane.width; x++) {
          final alpha = pixels.getUint8((y * _lane.width.toInt() + x) * 4 + 3);
          expect(alpha, 0, reason: 'pixel $x,$y is painted above the lane');
        }
      }
    });

    testWidgets('the white of a bumper reaches the top of the lane', (
      tester,
    ) async {
      final pixels = await _paintAbove(tester);

      final x = _drawing.project(0.025, 1).dx.round();
      final first = ((_headroom + 1) * _lane.width.toInt() + x) * 4;
      expect(
        [for (var i = 0; i < 4; i++) pixels.getUint8(first + i)],
        [255, 255, 255, 255],
      );
    });
  });
}
