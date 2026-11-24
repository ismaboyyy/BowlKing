import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/power_header.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/power_bar.dart';

const String _shortLabel = 'Frame 1 : Ball 1';
const String _longLabel = 'Frame 10 : Ball 3 and a very long label';

Future<void> _pump(WidgetTester tester, String label, double width) =>
    tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: PowerHeader(label: label, power: 0.5),
            ),
          ),
        ),
      ),
    );

void main() {
  group('PowerHeader', () {
    for (final width in [320.0, 390.0]) {
      testWidgets('the bar runs from the chip to the right edge at $width', (
        tester,
      ) async {
        await _pump(tester, _shortLabel, width);

        final chip = tester.getRect(find.byType(InfoChip));
        final bar = tester.getRect(find.byType(PowerBar));
        expect(bar.left, chip.right + HomeSizes.sectionGap);
        expect(bar.right, width);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a long chip leaves the bar its minimum width', (tester) async {
      await _pump(tester, _longLabel, 320);

      final bar = tester.getRect(find.byType(PowerBar));
      expect(bar.width, greaterThanOrEqualTo(GameSizes.powerBarMinWidth));
      expect(bar.right, 320);
      expect(tester.takeException(), isNull);
    });

    testWidgets('centers the label over the bar', (tester) async {
      await _pump(tester, _shortLabel, 390);

      final text = AppLocalizations.of(tester.element(find.byType(PowerBar)));
      final bar = tester.getRect(find.byKey(const ValueKey('power-track')));
      final label = tester.getRect(find.text(text.throwPower));
      expect(label.center.dx, closeTo(bar.center.dx, 0.5));
      expect(label.bottom, lessThanOrEqualTo(bar.top));
    });
  });
}
