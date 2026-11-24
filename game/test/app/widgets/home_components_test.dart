import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/bumpers_toggle.dart';
import 'package:game/app/widgets/lane_view.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/app/widgets/sky_background.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/repositories/haptics_repository.dart';

class _FakeHapticsRepository implements HapticsRepository {
  int taps = 0;

  @override
  Future<void> tap() async => taps++;

  @override
  Future<void> confirmThrow() async {}

  @override
  Future<void> rejectThrow() async {}

  @override
  Future<void> hitPins() async {}
}

void main() {
  for (final language in ['en', 'fr']) {
    testWidgets('shared Home controls work in $language', (tester) async {
      var taps = 0;
      final haptics = _FakeHapticsRepository();
      await tester.pumpWidget(
        RepositoryProvider<HapticsRepository>.value(
          value: haptics,
          child: MaterialApp(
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
                        child: CandyCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InfoChip(label: text.highScore(128)),
                              OptionChip(
                                label: text.languageFrench,
                                selected: true,
                                onSelected: () => taps++,
                              ),
                              BumpersToggle(
                                value: true,
                                label: text.bumpers,
                                onChanged: () => taps++,
                              ),
                              PrimaryButton(
                                label: text.startGame,
                                onPressed: () => taps++,
                              ),
                              SecondaryButton(
                                label: text.home,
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
        ),
      );
      final option = find.byType(OptionChip);
      expect(
        tester.getSize(option).shortestSide,
        greaterThanOrEqualTo(HomeSizes.tapTarget),
      );
      await tester.tap(option);
      await tester.tap(find.byType(BumpersToggle));
      await tester.tap(find.byType(PrimaryButton));
      await tester.tap(find.byType(SecondaryButton));
      await tester.pump();
      expect(taps, 4);
      expect(haptics.taps, 4);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['en', 'fr']) {
    Widget localized(Widget child) => MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

    testWidgets('primary button pulses by default while enabled in '
        '$language', (tester) async {
      for (final (pulsing, enabled, animates) in [
        (null, true, true),
        (false, true, false),
        (null, false, false),
      ]) {
        await tester.pumpWidget(
          localized(
            pulsing == null
                ? PrimaryButton(
                    label: 'Start game',
                    onPressed: enabled ? () {} : null,
                  )
                : PrimaryButton(
                    label: 'Start game',
                    pulsing: pulsing,
                    onPressed: enabled ? () {} : null,
                  ),
          ),
        );
        expect(tester.hasRunningAnimations, animates);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('option chip pops once when selected in $language', (
      tester,
    ) async {
      Widget chip({required bool selected}) => localized(
        OptionChip(label: 'FR', selected: selected, onSelected: () {}),
      );
      await tester.pumpWidget(chip(selected: false));
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(chip(selected: true));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('option chip shows a leading widget in $language', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(120, 200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        localized(
          OptionChip(
            label: language == 'fr' ? 'Moyenne' : 'Medium',
            selected: false,
            onSelected: () {},
            leading: const SizedBox.square(key: ValueKey('dot'), dimension: 16),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('dot')), findsOneWidget);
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

  testWidgets('lane supports every pin layout with and without bumpers', (
    tester,
  ) async {
    for (final pins in pinCounts) {
      for (final bumpers in [true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LaneView(pins: PinLayout(pins).spots, bumpers: bumpers),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('lane repaints when the bumpers change', (tester) async {
    CustomPainter painter({required bool bumpers}) => tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(LaneView),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter!;
    Future<void> pumpLane({required bool bumpers}) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LaneView(pins: PinLayout(10).spots, bumpers: bumpers),
        ),
      ),
    );

    await pumpLane(bumpers: false);
    final withoutBumpers = painter(bumpers: false);
    await pumpLane(bumpers: true);

    expect(painter(bumpers: true).shouldRepaint(withoutBumpers), isTrue);
  });
}
