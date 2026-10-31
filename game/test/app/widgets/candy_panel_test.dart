import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/widgets/candy_panel.dart';

const double _panelWidth = 360;

Widget _localized(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: AppLocalizations.localizationsDelegates,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(width: _panelWidth, child: child),
    ),
  ),
);

void main() {
  group('CandyPanel', () {
    for (final language in ['en', 'fr']) {
      group(language, () {
        testWidgets('wraps a long message inside the stripes', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              CandyPanel(
                child: Builder(
                  builder: (context) =>
                      Text(AppLocalizations.of(context).noGyroscopeMessage),
                ),
              ),
            ),
          );

          final panel = tester.getRect(find.byType(CandyPanel));
          final text = tester.getRect(find.byType(Text));
          const inset = AppSizes.panelStripeWidth + AppSizes.panelPadding;
          expect(text.left - panel.left, inset);
          expect(text.right, lessThanOrEqualTo(panel.right - inset));
          expect(text.bottom, lessThanOrEqualTo(panel.bottom - inset));
          expect(tester.takeException(), isNull);
        });

        testWidgets('fills with panelFill under a hard shadow', (tester) async {
          await tester.pumpWidget(
            _localized(language, const CandyPanel(child: SizedBox())),
          );

          final boxes = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(CandyPanel),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration as BoxDecoration)
              .toList();
          final shadow = boxes.first.boxShadow!.single;
          expect(shadow.blurRadius, 0);
          expect(shadow.offset, AppSizes.panelShadow);
          expect(boxes.last.color, AppColors.panelFill);
        });

        testWidgets('keeps the stripes still by default', (tester) async {
          await tester.pumpWidget(
            _localized(language, const CandyPanel(child: SizedBox())),
          );

          expect(tester.hasRunningAnimations, isFalse);
        });

        testWidgets('slides the stripes when asked', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              const CandyPanel(moving: true, child: SizedBox()),
            ),
          );

          expect(tester.hasRunningAnimations, isTrue);
        });
      });
    }
  });
}
