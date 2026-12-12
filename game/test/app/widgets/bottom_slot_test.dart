import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/bottom_slot.dart';

const Size _screen = Size(400, 800);
const double _safeArea = 34;

void main() {
  for (final language in ['en', 'fr']) {
    testWidgets('BottomSlot stays above the bottom safe area in $language', (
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
            child: MediaQuery(
              data: const MediaQueryData(
                padding: EdgeInsets.only(bottom: _safeArea),
              ),
              child: Stack(
                children: [
                  BottomSlot(
                    child: Builder(
                      builder: (context) =>
                          Text(AppLocalizations.of(context).throwBall),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final rect = tester.getRect(find.byType(Text));
      expect(rect.bottom, _screen.height - HomeSizes.pagePadding - _safeArea);
      expect(rect.left, HomeSizes.pagePadding);
      expect(rect.right, _screen.width - HomeSizes.pagePadding);
      expect(tester.takeException(), isNull);
    });
  }
}
