import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/widgets/outlined_text.dart';

const double _narrowWidth = 120;

const Map<String, String> _labels = {
  'en': 'Play again',
  'fr': 'Rejouer une partie',
};

Widget _localized(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: AppLocalizations.localizationsDelegates,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

OutlinedText _label(String text, {int? maxLines = 1}) => OutlinedText(
  text,
  style: AppTextStyles.button,
  color: AppColors.white,
  outlineColor: AppColors.ink,
  outlineWidth: AppSizes.buttonOutline,
  shadowColor: AppColors.ink,
  shadowOffset: AppSizes.textShadow,
  maxLines: maxLines,
);

void main() {
  group('OutlinedText', () {
    for (final MapEntry(key: language, value: text) in _labels.entries) {
      group(language, () {
        testWidgets('reads its text once', (tester) async {
          final semantics = tester.ensureSemantics();
          await tester.pumpWidget(_localized(language, _label(text)));

          expect(find.bySemanticsLabel(text), findsOneWidget);
          semantics.dispose();
        });

        testWidgets('draws the outline under the fill', (tester) async {
          await tester.pumpWidget(_localized(language, _label(text)));

          final layers = tester.widgetList<Text>(find.text(text)).toList();
          expect(
            layers.first.style?.foreground?.color,
            isSameColorAs(AppColors.ink),
          );
          expect(
            layers.first.style?.foreground?.strokeWidth,
            AppSizes.buttonOutline * 2,
          );
          expect(
            layers.first.style?.shadows?.single.offset,
            AppSizes.textShadow,
          );
          expect(layers.last.style?.color, AppColors.white);
        });

        testWidgets('shrinks a single line to fit its width', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              SizedBox(width: _narrowWidth, child: _label(text)),
            ),
          );

          expect(
            tester.getSize(find.byType(OutlinedText)).width,
            lessThanOrEqualTo(_narrowWidth),
          );
          final fill = tester.renderObject<RenderParagraph>(
            find.text(text).last,
          );
          expect(fill.didExceedMaxLines, isFalse);
        });

        testWidgets('wraps when lines are not limited', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              SizedBox(
                width: _narrowWidth,
                child: _label(text, maxLines: null),
              ),
            ),
          );

          expect(find.byType(FittedBox), findsNothing);
          final fill = tester.renderObject<RenderParagraph>(
            find.text(text).last,
          );
          expect(fill.size.width, lessThanOrEqualTo(_narrowWidth));
        });
      });
    }
  });
}
