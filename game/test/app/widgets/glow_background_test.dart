import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/widgets/glow_background.dart';

Widget _localized(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: AppLocalizations.localizationsDelegates,
  child: Directionality(textDirection: TextDirection.ltr, child: child),
);

const Duration _pulseCheck = Duration(milliseconds: 600);

Color _glowColor(WidgetTester tester) {
  final glow = tester
      .widgetList<DecoratedBox>(find.byType(DecoratedBox))
      .last
      .decoration;
  return ((glow as BoxDecoration).gradient! as RadialGradient).colors.first;
}

void main() {
  group('GlowBackground', () {
    for (final language in ['en', 'fr']) {
      group(language, () {
        testWidgets('fills the screen behind its child', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              GlowBackground(
                child: Builder(
                  builder: (context) =>
                      Text(AppLocalizations.of(context).missingSensorsTitle),
                ),
              ),
            ),
          );

          expect(
            tester.getSize(find.byType(GlowBackground)),
            tester.view.physicalSize / tester.view.devicePixelRatio,
          );
          expect(find.byType(Text), findsOneWidget);
        });

        testWidgets('goes from teal500 to teal700 under a glow', (
          tester,
        ) async {
          await tester.pumpWidget(
            _localized(language, const GlowBackground(child: SizedBox())),
          );

          final gradients = tester
              .widgetList<DecoratedBox>(find.byType(DecoratedBox))
              .map((box) => (box.decoration as BoxDecoration).gradient)
              .toList();
          final sky = gradients.first! as LinearGradient;
          expect(sky.colors.sublist(1), [AppColors.teal500, AppColors.teal700]);
          expect(gradients.last, isA<RadialGradient>());
        });

        testWidgets('keeps the glow still by default', (tester) async {
          await tester.pumpWidget(
            _localized(language, const GlowBackground(child: SizedBox())),
          );
          final before = _glowColor(tester);
          await tester.pump(_pulseCheck);

          expect(_glowColor(tester), before);
          expect(tester.hasRunningAnimations, isFalse);
        });

        testWidgets('pulses the glow when asked', (tester) async {
          await tester.pumpWidget(
            _localized(
              language,
              const GlowBackground(pulsing: true, child: SizedBox()),
            ),
          );
          final before = _glowColor(tester);
          await tester.pump(_pulseCheck);

          expect(_glowColor(tester), isNot(before));
          expect(tester.hasRunningAnimations, isTrue);
        });
      });
    }
  });
}
