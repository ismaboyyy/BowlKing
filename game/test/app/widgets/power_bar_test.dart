import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/widgets/power_bar.dart';

const double _wideWidth = 200;

Future<void> _pump(
  WidgetTester tester,
  String language,
  double power, {
  Axis axis = Axis.vertical,
}) => tester.pumpWidget(
  Localizations(
    locale: Locale(language),
    delegates: AppLocalizations.localizationsDelegates,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: _wideWidth,
          child: PowerBar(power: power, axis: axis),
        ),
      ),
    ),
  ),
);

double _filled(WidgetTester tester) {
  final fill = tester.widget<Align>(find.byKey(const ValueKey('power-fill')));
  return fill.heightFactor ?? fill.widthFactor!;
}

void main() {
  group('PowerBar', () {
    for (final language in ['en', 'fr']) {
      testWidgets('shows its label in $language', (tester) async {
        await _pump(tester, language, 0.5);

        final text = AppLocalizations.of(tester.element(find.byType(PowerBar)));
        expect(find.text(text.throwPower), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('fills from the bottom up to its power', (tester) async {
      for (final power in [0.0, 0.25, 0.5, 1.0]) {
        await _pump(tester, 'en', power);
        await tester.pumpAndSettle();
        expect(_filled(tester), power);
      }
    });

    testWidgets('shows its first value at once', (tester) async {
      await _pump(tester, 'en', 0.5);

      expect(_filled(tester), 0.5);
    });

    testWidgets('can fill from empty when it first shows', (tester) async {
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: AppLocalizations.localizationsDelegates,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: PowerBar(power: 0.8, fillsFromEmpty: true)),
          ),
        ),
      );
      expect(_filled(tester), 0);

      await tester.pump(powerFillFromEmptyDuration ~/ 2);
      expect(_filled(tester), allOf(greaterThan(0), lessThan(0.8)));
      await tester.pumpAndSettle();
      expect(_filled(tester), 0.8);
    });

    testWidgets('fills smoothly when the power changes', (tester) async {
      await _pump(tester, 'en', 0);
      await _pump(tester, 'en', 1);
      await tester.pump(powerCatchUpDuration ~/ 2);

      expect(_filled(tester), allOf(greaterThan(0), lessThan(1)));
      await tester.pumpAndSettle();
      expect(_filled(tester), 1);
    });

    testWidgets('keeps a power outside 0 to 1 inside the bar', (tester) async {
      await _pump(tester, 'en', 1.5);
      await tester.pumpAndSettle();
      expect(_filled(tester), 1);

      await _pump(tester, 'en', -0.5);
      await tester.pumpAndSettle();
      expect(_filled(tester), 0);
    });

    testWidgets('is a vertical bar', (tester) async {
      await _pump(tester, 'en', 0.5);

      final size = tester.getSize(find.byKey(const ValueKey('power-track')));
      expect(size.height, greaterThan(size.width));
    });

    testWidgets('a horizontal bar fills from the left across its width', (
      tester,
    ) async {
      for (final power in [0.0, 0.25, 1.0]) {
        await _pump(tester, 'en', power, axis: Axis.horizontal);
        await tester.pumpAndSettle();
        expect(_filled(tester), power);
      }
      final size = tester.getSize(find.byKey(const ValueKey('power-track')));
      expect(size.width, _wideWidth);
      expect(size.height, lessThan(size.width));
    });

    testWidgets('a horizontal bar goes from green on the left to red', (
      tester,
    ) async {
      await _pump(tester, 'en', 1, axis: Axis.horizontal);

      final gradient =
          (tester
                          .widget<DecoratedBox>(
                            find.byKey(const ValueKey('power-gradient')),
                          )
                          .decoration
                      as BoxDecoration)
                  .gradient!
              as LinearGradient;
      expect(gradient.colors, [AppColors.teal500, AppColors.coral]);
      expect(gradient.begin, Alignment.centerLeft);
      expect(gradient.end, Alignment.centerRight);
    });

    testWidgets('goes from green at the bottom to red at the top', (
      tester,
    ) async {
      await _pump(tester, 'en', 1);

      final gradient =
          (tester
                          .widget<DecoratedBox>(
                            find.byKey(const ValueKey('power-gradient')),
                          )
                          .decoration
                      as BoxDecoration)
                  .gradient!
              as LinearGradient;
      expect(gradient.colors, [AppColors.teal500, AppColors.coral]);
      expect(gradient.begin, Alignment.bottomCenter);
      expect(gradient.end, Alignment.topCenter);
    });

    testWidgets('has a white border', (tester) async {
      await _pump(tester, 'en', 0.5);

      final track =
          tester
                  .widget<DecoratedBox>(
                    find.byKey(const ValueKey('power-track')),
                  )
                  .decoration
              as BoxDecoration;
      expect(track.border!.top.color, AppColors.white);
    });

    testWidgets('tells its value to screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, 'en', 0.5);

      expect(
        tester.getSemantics(find.byType(PowerBar)),
        matchesSemantics(label: 'Throw strength', value: '50%'),
      );
      semantics.dispose();
    });
  });
}
