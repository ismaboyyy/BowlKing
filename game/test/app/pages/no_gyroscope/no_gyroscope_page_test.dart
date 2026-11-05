import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/no_gyroscope/no_gyroscope_page.dart';

const Size _smallScreen = Size(320, 568);

/// The idle animations loop forever, so the test waits a fixed time instead of
/// waiting for them to stop. 3,000 ms is past the stamp landing.
const Duration _waitBeforeCheck = Duration(milliseconds: 3_000);

void main() {
  group('NoGyroscopePage', () {
    for (final language in ['en', 'fr']) {
      testWidgets('shows the title and the message in $language', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        tester.view.physicalSize = _smallScreen * tester.view.devicePixelRatio;
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const NoGyroscopePage(),
          ),
        );
        await tester.pump(_waitBeforeCheck);

        final l10n = AppLocalizations.of(
          tester.element(find.byType(NoGyroscopePage)),
        );
        expect(find.bySemanticsLabel(l10n.noGyroscopeTitle), findsOneWidget);
        expect(find.text(l10n.noGyroscopeMessage), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }
  });
}
