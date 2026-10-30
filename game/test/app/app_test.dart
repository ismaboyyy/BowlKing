import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/app.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_sizes.dart';

void main() {
  group('App', () {
    for (final language in ['en', 'fr']) {
      testWidgets('starts in $language when the phone is in $language', (
        tester,
      ) async {
        tester.platformDispatcher.localesTestValue = [Locale(language)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await tester.pumpWidget(const App());

        final context = tester.element(find.byType(Scaffold));
        expect(AppLocalizations.of(context).localeName, language);
      });
    }

    testWidgets('caps the text scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const App());

      final context = tester.element(find.byType(Scaffold));
      expect(MediaQuery.textScalerOf(context).scale(1), AppSizes.maxTextScale);
    });
  });
}
