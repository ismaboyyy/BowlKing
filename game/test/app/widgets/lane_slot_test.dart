import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/widgets/lane_slot.dart';

const Size _screen = Size(400, 800);
const double _top = 120;

void main() {
  testWidgets('LaneSlot centers a wide lane from its top to the bottom', (
    tester,
  ) async {
    tester.view.physicalSize = _screen * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    const lane = SizedBox.expand(key: ValueKey('lane'));
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [LaneSlot(top: _top, child: lane)],
        ),
      ),
    );

    final rect = tester.getRect(find.byKey(const ValueKey('lane')));
    expect(rect.top, _top);
    expect(rect.bottom, _screen.height);
    expect(rect.width, closeTo(_screen.width * AppSizes.laneWidth, 0.01));
    expect(rect.center.dx, closeTo(_screen.width / 2, 0.01));
  });
}
