import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/app.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_placeholder_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/lane_view.dart';
import 'package:game/app/widgets/lane_guides_toggle.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

class FakeHighScoreRepository implements HighScoreRepository {
  int score = 0;
  bool fail = false;
  Completer<int>? pending;

  @override
  Future<int> readHighScore() async {
    if (fail) throw StateError('Storage unavailable');
    return pending?.future ?? score;
  }

  @override
  Future<void> saveHighScore(int score) async {
    if (score > this.score) this.score = score;
  }
}

class FakeLocaleRepository implements LocaleRepository {
  Language? language;
  bool fail = false;
  final List<Language> saved = [];
  Completer<Language?>? pending;

  @override
  Future<Language?> readLanguage() async {
    if (fail) throw StateError('Storage unavailable');
    return pending?.future ?? language;
  }

  @override
  Future<void> saveLanguage(Language language) async {
    if (fail) throw StateError('Storage unavailable');
    saved.add(language);
    this.language = language;
  }
}

class FakeDeviceLocaleRepository implements DeviceLocaleRepository {
  FakeDeviceLocaleRepository([this.language]);
  Language? language;

  @override
  Language? readDeviceLanguage() => language;
}

void main() {
  Future<LocaleCubit> pumpHome(
    WidgetTester tester,
    Language language, {
    Size size = const Size(390, 844),
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeLocaleRepository();
    final cubit = LocaleCubit(
      ResolveLocale(repository, FakeDeviceLocaleRepository(language)),
      repository,
    );
    addTearDown(cubit.close);
    await cubit.resolve();
    await tester.pumpWidget(
      App(
        localeCubit: cubit,
        highScoreRepository: FakeHighScoreRepository()..score = 128,
      ),
    );
    await tester.pump();
    return cubit;
  }

  for (final language in Language.values) {
    testWidgets('Home is localized in ${language.name}', (tester) async {
      await pumpHome(tester, language);
      final context = tester.element(find.byType(Scaffold));
      final text = AppLocalizations.of(context);
      expect(text.localeName, language.name);
      expect(find.text(text.highScore(128)), findsWidgets);
      expect(find.text(text.startGame), findsWidgets);
      expect(find.text(text.laneGuides), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('switching language keeps the selected game settings', (
    tester,
  ) async {
    final cubit = await pumpHome(tester, Language.en);
    await tester.tap(find.byKey(const ValueKey('pins-3')));
    await tester.pump();
    await tester.tap(find.text('FR'));
    await tester.pump();
    expect(cubit.state.language, Language.fr);
    expect(find.text('Guides de piste'), findsOneWidget);
    expect(tester.widget<LaneView>(find.byType(LaneView)).pins.pinCount, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guides toggle and selected settings reach the placeholder', (
    tester,
  ) async {
    await pumpHome(tester, Language.en);
    await tester.tap(find.byKey(const ValueKey('pins-7')));
    await tester.tap(find.byKey(const ValueKey('frames-2')));
    await tester.tap(find.byType(LaneGuidesToggle));
    await tester.pump();
    expect(tester.widget<LaneView>(find.byType(LaneView)).laneGuides, isFalse);
    await tester.tap(find.text('Start game').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester
          .widget<GamePlaceholderPage>(find.byType(GamePlaceholderPage))
          .settings,
      GameSettings(pinCount: 7, frameCount: 2, laneGuides: false),
    );
    Navigator.of(tester.element(find.byType(GamePlaceholderPage))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<LaneView>(find.byType(LaneView)).pins.pinCount, 7);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings card fits above the home indicator', (tester) async {
    const phone = Size(402, 874);
    const notch = 62.0;
    const homeIndicator = 34.0;
    tester.view.padding = FakeViewPadding(
      top: notch * tester.view.devicePixelRatio,
      bottom: homeIndicator * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetPadding);
    await pumpHome(tester, Language.en, size: phone);
    final card = tester.getRect(find.byType(CandyCard));
    expect(card.bottom, lessThanOrEqualTo(phone.height - homeIndicator));
  });

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(600, 960),
  ]) {
    testWidgets('French fits at ${size.width} with large system text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpHome(tester, Language.fr, size: size);
      final context = tester.element(find.byType(Scaffold));
      expect(MediaQuery.textScalerOf(context).scale(1), AppSizes.maxTextScale);
      expect(find.byType(Scrollable), findsNothing);
      final screen = Offset.zero & size;
      bool onScreen(Finder finder) {
        final rect = tester.getRect(finder);
        return screen.intersect(rect) == rect;
      }

      for (final option in find.byType(OptionChip).evaluate()) {
        final box = tester.getSize(find.byWidget(option.widget));
        expect(box.width, greaterThanOrEqualTo(48));
        expect(box.height, greaterThanOrEqualTo(48));
        expect(onScreen(find.byWidget(option.widget)), isTrue);
      }
      expect(onScreen(find.byType(LaneGuidesToggle)), isTrue);
      expect(onScreen(find.text('Jouer').last), isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
