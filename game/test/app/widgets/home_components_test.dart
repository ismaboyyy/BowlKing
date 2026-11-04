import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_panel.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/lane_guides_toggle.dart';
import 'package:game/app/widgets/lane_view.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/sky_background.dart';
import 'package:game/domain/entities/pin_layout.dart';

void main() {
  for (final language in ['en', 'fr']) {
    testWidgets('shared Home controls work in $language', (tester) async {
      var taps = 0;
      final haptics = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final text = AppLocalizations.of(context);
              return Scaffold(
                body: SkyBackground(
                  child: Center(
                    child: SizedBox(
                      width: 300,
                      child: CandyPanel(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InfoChip(label: text.highScore(128)),
                            OptionChip(
                              label: text.languageFrench,
                              selected: true,
                              onSelected: () => taps++,
                            ),
                            LaneGuidesToggle(
                              value: true,
                              label: text.laneGuides,
                              onChanged: () => taps++,
                            ),
                            PrimaryButton(
                              label: text.startGame,
                              onPressed: () => taps++,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      final option = find.byType(OptionChip);
      expect(
        tester.getSize(option).shortestSide,
        greaterThanOrEqualTo(HomeSizes.tapTarget),
      );
      await tester.tap(option);
      await tester.tap(find.byType(LaneGuidesToggle));
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      expect(taps, 3);
      expect(haptics.length, 3);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('disabled primary button cannot activate', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: 'Start game', onPressed: null),
        ),
      ),
    );
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('lane supports every pin layout with and without guides', (
    tester,
  ) async {
    for (final pins in pinCounts) {
      for (final guides in [true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LaneView(pins: PinLayout(pins), laneGuides: guides),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });
}
