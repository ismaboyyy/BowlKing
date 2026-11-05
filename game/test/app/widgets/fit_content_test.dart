import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/widgets/fit_content.dart';

const Size _screen = Size(320, 560);
const ValueKey<String> _content = ValueKey('content');

Future<void> _pumpContent(WidgetTester tester, double height) async {
  await tester.binding.setSurfaceSize(_screen);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    FitContent(
      child: SizedBox(key: _content, height: height),
    ),
  );
}

void main() {
  group('FitContent', () {
    testWidgets('keeps short content at full width and size', (tester) async {
      await _pumpContent(tester, 300);

      final content = tester.getRect(find.byKey(_content));
      expect(content.size, const Size(320, 300));
      expect(content.top, 0);
    });

    testWidgets('scales tall content down to the screen height', (
      tester,
    ) async {
      await _pumpContent(tester, 1_120);

      final content = tester.getRect(find.byKey(_content));
      expect(content.height, _screen.height);
      expect(content.width, _screen.width / 2);
      expect(find.byType(Scrollable), findsNothing);
    });
  });
}
