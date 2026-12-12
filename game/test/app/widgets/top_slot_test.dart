import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/top_slot.dart';

const Size _screen = Size(400, 800);

void main() {
  for (final language in ['en', 'fr']) {
    testWidgets('TopSlot spans the top inside the page padding in $language', (
      tester,
    ) async {
      tester.view.physicalSize = _screen * tester.view.devicePixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        Localizations(
          locale: Locale(language),
          delegates: AppLocalizations.localizationsDelegates,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              children: [
                TopSlot(
                  child: Builder(
                    builder: (context) =>
                        Text(AppLocalizations.of(context).home),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final rect = tester.getRect(find.byType(Text));
      expect(rect.top, HomeSizes.pagePadding);
      expect(rect.left, HomeSizes.pagePadding);
      expect(rect.right, _screen.width - HomeSizes.pagePadding);
      expect(tester.takeException(), isNull);
    });
  }
}
