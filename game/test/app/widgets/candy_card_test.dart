import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';

const double _cardWidth = 360;

Widget _localized(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: AppLocalizations.localizationsDelegates,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(width: _cardWidth, child: child),
    ),
  ),
);

void main() {
  group('CandyCard', () {
    for (final language in ['en', 'fr']) {
      group(language, () {
        testWidgets('wraps a long message inside the stripes', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              CandyCard(
                child: Builder(
                  builder: (context) =>
                      Text(AppLocalizations.of(context).missingSensorsMessage),
                ),
              ),
            ),
          );

          final card = tester.getRect(find.byType(CandyCard));
          final text = tester.getRect(find.byType(Text));
          const inset = HomeSizes.cardBorder + HomeSizes.pagePadding;
          expect(text.left - card.left, inset);
          expect(text.right, lessThanOrEqualTo(card.right - inset));
          expect(text.bottom, lessThanOrEqualTo(card.bottom - inset));
          expect(tester.takeException(), isNull);
        });

        testWidgets('fills with cardFill under a hard shadow', (tester) async {
          await tester.pumpWidget(
            _localized(language, const CandyCard(child: SizedBox())),
          );

          final boxes = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(CandyCard),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration as BoxDecoration)
              .toList();
          final shadow = boxes.first.boxShadow!.single;
          expect(shadow.blurRadius, 0);
          expect(shadow.offset, const Offset(0, HomeSizes.cardShadow));
          expect(boxes.last.color, AppColors.cardFill);
        });

        testWidgets('slides the stripes by default', (tester) async {
          await tester.pumpWidget(
            _localized(language, const CandyCard(child: SizedBox())),
          );

          expect(tester.hasRunningAnimations, isTrue);
        });

        testWidgets('keeps the stripes still when asked', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              const CandyCard(moving: false, child: SizedBox()),
            ),
          );

          expect(tester.hasRunningAnimations, isFalse);
        });
      });
    }
  });
}
