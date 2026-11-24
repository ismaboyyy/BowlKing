import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/no_motion_sensor/no_motion_sensor_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/domain/entities/motion_sensor.dart';

const Size _smallScreen = Size(320, 568);

/// The idle animations loop forever, so the test waits a fixed time instead of
/// waiting for them to stop. 3,000 ms is past the stamp landing.
const Duration _waitBeforeCheck = Duration(milliseconds: 3_000);

final List<
  ({
    Set<MotionSensor> missing,
    String Function(AppLocalizations) title,
    String Function(AppLocalizations) message,
  })
>
_cases = [
  (
    missing: {MotionSensor.gyroscope},
    title: (l10n) => l10n.missingGyroscopeTitle,
    message: (l10n) => l10n.missingGyroscopeMessage,
  ),
  (
    missing: {MotionSensor.accelerometer},
    title: (l10n) => l10n.missingAccelerometerTitle,
    message: (l10n) => l10n.missingAccelerometerMessage,
  ),
  (
    missing: {MotionSensor.gyroscope, MotionSensor.accelerometer},
    title: (l10n) => l10n.missingSensorsTitle,
    message: (l10n) => l10n.missingSensorsMessage,
  ),
];

void main() {
  group('NoMotionSensorPage', () {
    for (final language in ['en', 'fr']) {
      for (final sensors in _cases) {
        final name = sensors.missing.map((sensor) => sensor.name).join(' and ');

        testWidgets('names the missing $name in $language', (tester) async {
          final semantics = tester.ensureSemantics();
          tester.view.physicalSize =
              _smallScreen * tester.view.devicePixelRatio;
          addTearDown(tester.view.resetPhysicalSize);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: NoMotionSensorPage(missing: sensors.missing),
            ),
          );
          await tester.pump(_waitBeforeCheck);

          final l10n = AppLocalizations.of(
            tester.element(find.byType(NoMotionSensorPage)),
          );
          expect(find.bySemanticsLabel(sensors.title(l10n)), findsOneWidget);
          expect(find.text(sensors.message(l10n)), findsOneWidget);
          expect(tester.takeException(), isNull);
          semantics.dispose();
        });

        testWidgets(
          'fits a small screen with large text for the missing $name in '
          '$language',
          (tester) async {
            tester.view.physicalSize =
                _smallScreen * tester.view.devicePixelRatio;
            addTearDown(tester.view.resetPhysicalSize);
            tester.platformDispatcher.textScaleFactorTestValue = 2;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(language),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppSizes.maxTextScale,
                  child: child!,
                ),
                home: NoMotionSensorPage(missing: sensors.missing),
              ),
            );
            await tester.pump(_waitBeforeCheck);

            expect(find.byType(Scrollable), findsNothing);
            final screen = Offset.zero & _smallScreen;
            final card = tester.getRect(find.byType(CandyCard));
            expect(screen.intersect(card), card);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
