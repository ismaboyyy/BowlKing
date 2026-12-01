import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/widgets/outlined_text.dart';
import 'package:game/app/widgets/wave_text.dart';

const double _narrowWidth = 200;

const Duration _waveStart = Duration(milliseconds: 150);

const Duration _firstWaveDelay = Duration(milliseconds: 2_500);

Widget _localized(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: AppLocalizations.localizationsDelegates,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(width: _narrowWidth, child: child),
    ),
  ),
);

Widget _title({Duration delay = _firstWaveDelay}) => Builder(
  builder: (context) => WaveText(
    AppLocalizations.of(context).missingSensorsTitle,
    delay: delay,
    style: AppTextStyles.title,
    color: AppColors.yellow,
    outlineColor: AppColors.ink,
    outlineWidth: AppSizes.titleOutline,
    shadowColor: AppColors.ink,
    shadowOffset: AppSizes.textShadow,
  ),
);

List<double> _letterScales(WidgetTester tester) => tester
    .widgetList<Transform>(
      find.descendant(
        of: find.byType(WaveText),
        matching: find.byType(Transform),
      ),
    )
    .map((transform) => transform.transform.getMaxScaleOnAxis())
    .toList();

void main() {
  group('WaveText', () {
    for (final language in ['en', 'fr']) {
      group(language, () {
        testWidgets('reads its text once', (tester) async {
          final semantics = tester.ensureSemantics();
          await tester.pumpWidget(_localized(language, _title()));

          final text = AppLocalizations.of(
            tester.element(find.byType(WaveText)),
          ).missingSensorsTitle;
          expect(find.bySemanticsLabel(text), findsOneWidget);
          semantics.dispose();
        });

        testWidgets('draws one outlined letter per character', (tester) async {
          await tester.pumpWidget(_localized(language, _title()));

          final text = AppLocalizations.of(
            tester.element(find.byType(WaveText)),
          ).missingSensorsTitle;
          expect(
            find.byType(OutlinedText),
            findsNWidgets(text.replaceAll(' ', '').length),
          );
        });

        testWidgets('stays still before the first wave', (tester) async {
          await tester.pumpWidget(_localized(language, _title()));
          await tester.pump(_firstWaveDelay - _waveStart);

          expect(_letterScales(tester), everyElement(1));
        });

        testWidgets('grows the first letters before the last ones', (
          tester,
        ) async {
          await tester.pumpWidget(_localized(language, _title()));
          await tester.pump(_firstWaveDelay);
          await tester.pump(_waveStart);

          final scales = _letterScales(tester);
          expect(scales.first, greaterThan(1));
          expect(scales.last, 1);
        });

        testWidgets('starts at once with no delay', (tester) async {
          await tester.pumpWidget(
            _localized(language, _title(delay: Duration.zero)),
          );
          await tester.pump(Duration.zero);
          await tester.pump(_waveStart);

          expect(_letterScales(tester).first, greaterThan(1));
        });

        testWidgets('wraps between words inside a narrow width', (
          tester,
        ) async {
          await tester.pumpWidget(_localized(language, _title()));

          expect(
            tester.getSize(find.byType(WaveText)).width,
            lessThanOrEqualTo(_narrowWidth),
          );
          expect(tester.takeException(), isNull);
        });
      });
    }
  });
}
