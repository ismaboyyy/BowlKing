import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/widgets/fit_screen.dart';

const double _minHeight = 700;

Future<Size> _pumpFit(WidgetTester tester, Size screen) async {
  await tester.binding.setSurfaceSize(screen);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  late Size laidOut;
  await tester.pumpWidget(
    FitScreen(
      minHeight: _minHeight,
      builder: (context, size) {
        laidOut = size;
        return const SizedBox.expand(key: ValueKey('scene'));
      },
    ),
  );
  return laidOut;
}

void main() {
  group('FitScreen', () {
    testWidgets('uses the real size on a tall screen', (tester) async {
      const screen = Size(400, 900);
      final laidOut = await _pumpFit(tester, screen);

      expect(laidOut, screen);
      expect(tester.getRect(find.byKey(const ValueKey('scene'))).size, screen);
    });

    testWidgets('scales a short screen down instead of scrolling', (
      tester,
    ) async {
      const screen = Size(320, 560);
      final laidOut = await _pumpFit(tester, screen);

      expect(laidOut.height, _minHeight);
      expect(laidOut.width, screen.width * _minHeight / screen.height);
      expect(tester.getRect(find.byKey(const ValueKey('scene'))).size, screen);
      expect(find.byType(Scrollable), findsNothing);
    });
  });
}
