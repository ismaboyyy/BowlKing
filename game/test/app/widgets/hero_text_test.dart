import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/widgets/hero_text.dart';
import 'package:game/app/widgets/outlined_text.dart';

const double _narrowWidth = 280;

void main() {
  group('HeroText', () {
    for (final language in ['en', 'fr']) {
      testWidgets('fits each line of the Swing title in $language', (
        tester,
      ) async {
        await tester.pumpWidget(
          Localizations(
            locale: Locale(language),
            delegates: AppLocalizations.localizationsDelegates,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: _narrowWidth,
                  child: Builder(
                    builder: (context) =>
                        HeroText(AppLocalizations.of(context).swingTitle),
                  ),
                ),
              ),
            ),
          ),
        );

        final title = AppLocalizations.of(tester.element(find.byType(HeroText)))
            .swingTitle;
        final lines = title.split('\n');
        expect(find.byType(OutlinedText), findsNWidgets(lines.length));
        for (final line in lines) {
          expect(find.text(line), findsWidgets);
        }
        for (final element in find.byType(OutlinedText).evaluate()) {
          expect(
            tester.getSize(find.byWidget(element.widget)).width,
            lessThanOrEqualTo(_narrowWidth),
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  });
}
