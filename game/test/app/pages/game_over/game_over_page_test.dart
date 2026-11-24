import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game_over/game_over_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/domain/entities/game_result.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/scorecard.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/audio_repository.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/high_score_repository.dart';

class _HighScoreRepository implements HighScoreRepository {
  int score = 0;
  bool fails = false;
  Completer<int>? pending;

  @override
  Future<int> readHighScore() async {
    if (fails) throw StateError('Storage unavailable');
    return pending?.future ?? score;
  }

  @override
  Future<void> saveHighScore(int score) async => this.score = score;
}

class _AudioRepository implements AudioRepository {
  final List<Sound> played = [];
  @override
  Future<void> play(Sound sound) async => played.add(sound);
  @override
  Future<void> stop(Sound sound) async {}
  @override
  Future<void> startMusic() async {}
  @override
  Future<void> pauseMusic() async {}
  @override
  Future<void> resumeMusic() async {}
}

class _HapticsRepository implements HapticsRepository {
  @override
  Future<void> tap() async {}
  @override
  Future<void> confirmThrow() async {}
  @override
  Future<void> rejectThrow() async {}
  @override
  Future<void> hitPins() async {}
}

GameResult _result() {
  final settings = GameSettings(pinCount: 3, frameCount: 1, bumpers: false);
  final scorecard = Scorecard(settings).addBall(3).addBall(3).addBall(3);
  return GameResult(settings: settings, scorecard: scorecard, finalScore: 9);
}

void main() {
  late _HighScoreRepository repository;
  late _AudioRepository audio;
  late int replays;

  Future<void> pumpPage(
    WidgetTester tester,
    String language, {
    Size size = const Size(390, 844),
    GameResult? result,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final audioCubit = AudioCubit(audio);
    addTearDown(audioCubit.close);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<HighScoreRepository>.value(value: repository),
          RepositoryProvider<HapticsRepository>.value(
            value: _HapticsRepository(),
          ),
        ],
        child: BlocProvider.value(
          value: audioCubit,
          child: MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.maxTextScale,
              child: child!,
            ),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => GameOverPage(
                      result: result ?? _result(),
                      onPlayAgain: () => replays++,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  setUp(() {
    repository = _HighScoreRepository();
    audio = _AudioRepository();
    replays = 0;
  });

  for (final language in ['en', 'fr']) {
    testWidgets('shows score, frames and record in $language', (tester) async {
      await pumpPage(tester, language);
      final text = AppLocalizations.of(
        tester.element(find.byType(GameOverPage)),
      );
      expect(find.text(text.finalScore.toUpperCase()), findsOneWidget);
      expect(find.text(text.newHighScore), findsWidgets);
      expect(find.text(text.playAgain), findsWidgets);
      expect(find.text('XXX'), findsOneWidget);
      expect(find.byType(CandyCard), findsOneWidget);
      expect(repository.score, 9);
      expect(audio.played, [Sound.gameOver, Sound.newHighScore]);
      await tester.pump();
      expect(audio.played, [Sound.gameOver, Sound.newHighScore]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Home returns to the first route in $language', (tester) async {
      await pumpPage(tester, language);
      await tester.tap(find.byType(SecondaryButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(GameOverPage), findsNothing);
      expect(find.text('open'), findsOneWidget);
      expect(audio.played.last, Sound.buttonTap);
    });

    testWidgets('Play again forwards the action once in $language', (
      tester,
    ) async {
      await pumpPage(tester, language);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(replays, 1);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      expect(replays, 1);
      expect(tester.takeException(), isNull);
    });

    for (final size in [const Size(320, 568), const Size(600, 960)]) {
      testWidgets('fits large text at ${size.width} in $language', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final settings = GameSettings();
        var scorecard = Scorecard(settings);
        for (var i = 0; i < 12; i++) {
          scorecard = scorecard.addBall(10);
        }
        await pumpPage(
          tester,
          language,
          size: size,
          result: GameResult(
            settings: settings,
            scorecard: scorecard,
            finalScore: 300,
          ),
        );
        expect(find.byKey(const ValueKey('frame-9')), findsOneWidget);
        expect(find.byType(Scrollable), findsNothing);
        final screen = Offset.zero & size;
        for (final type in [CandyCard, PrimaryButton, SecondaryButton]) {
          final rect = tester.getRect(find.byType(type));
          expect(screen.intersect(rect), rect);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('equal and lower scores have no record badge', (tester) async {
    for (final score in [9, 10]) {
      repository.score = score;
      await pumpPage(tester, 'en');
      expect(find.text('New high score!'), findsNothing);
      expect(
        audio.played.where((sound) => sound == Sound.newHighScore),
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('storage failure leaves the score and buttons available', (
    tester,
  ) async {
    repository.fails = true;
    await pumpPage(tester, 'en');
    expect(find.text('XXX'), findsOneWidget);
    expect(find.text('New high score!'), findsNothing);
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a storage timeout enables the buttons without a record', (
    tester,
  ) async {
    repository.pending = Completer<int>();
    await pumpPage(tester, 'en');
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
    await tester.pump(const Duration(milliseconds: 3_000));
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNotNull,
    );
    expect(find.text('New high score!'), findsNothing);
    repository.pending!.complete(0);
    await tester.pump();
  });

  testWidgets('system back stays on Game over', (tester) async {
    await pumpPage(tester, 'en');
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GameOverPage), findsOneWidget);
  });
}
