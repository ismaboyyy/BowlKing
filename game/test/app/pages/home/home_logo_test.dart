import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/home/home_logo.dart';
import 'package:game/app/theme/home_sizes.dart';

Future<void> _pumpLogo(WidgetTester tester, String language) =>
    tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: HomeLogo()),
      ),
    );

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find.descendant(
        of: find.byType(HomeLogo),
        matching: find.byType(ScaleTransition),
      ),
    )
    .scale
    .value;

double _turns(WidgetTester tester) => tester
    .widget<RotationTransition>(
      find.descendant(
        of: find.byType(HomeLogo),
        matching: find.byType(RotationTransition),
      ),
    )
    .turns
    .value;

void main() {
  group('HomeLogo', () {
    for (final language in ['en', 'fr']) {
      testWidgets('pops in, then tilts in $language', (tester) async {
        await _pumpLogo(tester, language);
        expect(_scale(tester), 0);
        final restingTilt = _turns(tester);

        await tester.pump();
        await tester.pump(HomeSizes.logoPopDuration);
        await tester.pump();
        expect(_scale(tester), 1);

        // Leaves time for the tilt to start; a full half sway would land back
        // on the resting tilt, so check a quarter of it.
        await tester.pump(HomeSizes.logoPopDuration);
        await tester.pump(HomeSizes.logoSwayHalf ~/ 4);
        expect(_turns(tester), isNot(restingTilt));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
