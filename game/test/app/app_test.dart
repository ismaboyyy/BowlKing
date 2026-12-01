import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/app.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_page.dart';
import 'package:game/app/pages/game/ball_weight_card.dart';
import 'package:game/app/pages/game/result_view.dart';
import 'package:game/app/pages/game/swing_view.dart';
import 'package:game/app/pages/game/throw_animation.dart';
import 'package:game/app/pages/game/throw_not_detected_view.dart';
import 'package:game/app/pages/game/throw_setup_view.dart';
import 'package:game/app/pages/game_over/game_over_page.dart';
import 'package:game/app/pages/home/home_page.dart';
import 'package:game/app/pages/no_motion_sensor/no_motion_sensor_page.dart';
import 'package:game/app/pages/splash/splash_cubit.dart';
import 'package:game/app/pages/splash/splash_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/lane_view.dart';
import 'package:game/app/widgets/aim_arrow.dart';
import 'package:game/app/widgets/bumpers_toggle.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/app/widgets/power_bar.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/secondary_button.dart';
import 'package:game/app/widgets/scorecard_view.dart';
import 'package:game/app/widgets/wave_text.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/entities/motion_sensor.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/audio_repository.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/bumpers_repository.dart';
import 'package:game/domain/repositories/haptics_repository.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

class FakeHapticsRepository implements HapticsRepository {
  int knocks = 0;

  @override
  Future<void> tap() async {}

  @override
  Future<void> confirmThrow() async {}

  @override
  Future<void> rejectThrow() async {}

  @override
  Future<void> hitPins() async => knocks++;
}

class FakeThrowDetectorRepository implements ThrowDetectorRepository {
  FakeThrowDetectorRepository({this.missing = const {}});

  final Set<MotionSensor> missing;
  Completer<ThrowDetection> detection = Completer();
  void Function(double angle)? aimChanged;
  void Function(double speed)? speedChanged;

  @override
  Future<Set<MotionSensor>> findMissingSensors() async => missing;

  @override
  Future<ThrowDetection> detectThrow({
    void Function(double angle)? onAim,
    void Function(double speed)? onSpeed,
    Future<double?>? confirmedAim,
  }) {
    aimChanged = onAim;
    speedChanged = onSpeed;
    detection = Completer();
    return detection.future;
  }

  @override
  void cancelDetection() {
    if (!detection.isCompleted) {
      detection.complete(
        const ThrowDetection(status: DetectionStatus.cancelled),
      );
    }
  }
}

class FakeBumpersRepository implements BumpersRepository {
  bool? bumpers;

  @override
  Future<bool?> readBumpers() async => bumpers;

  @override
  Future<void> saveBumpers(bool on) async => bumpers = on;
}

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

class FakeAudioRepository implements AudioRepository {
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

/// Long enough for the page transition; No gyroscope never settles.
const Duration _transition = Duration(milliseconds: 1_000);

/// Past the largest aim, so the ball ends at the lane edge or its bumper.
const double _offLaneAim = 1;

void main() {
  const screenshotDirectory = String.fromEnvironment('PR_SCREENSHOTS');
  final screenshotBoundary = GlobalKey();
  late FakeAudioRepository audio;
  late FakeHapticsRepository haptics;
  late FakeThrowDetectorRepository throwDetector;
  late FakeBumpersRepository bumpers;
  late FakeHighScoreRepository highScore;

  Future<LocaleCubit> pumpApp(
    WidgetTester tester,
    Language language, {
    Set<MotionSensor> missingSensors = const {},
    Size size = const Size(390, 844),
    bool? savedBumpers,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeLocaleRepository();
    final cubit = LocaleCubit(
      ResolveLocale(repository, FakeDeviceLocaleRepository(language)),
      repository,
    );
    addTearDown(cubit.close);
    audio = FakeAudioRepository();
    final audioCubit = AudioCubit(audio);
    addTearDown(audioCubit.close);
    haptics = FakeHapticsRepository();
    throwDetector = FakeThrowDetectorRepository(missing: missingSensors);
    bumpers = FakeBumpersRepository()..bumpers = savedBumpers;
    highScore = FakeHighScoreRepository()..score = 128;
    await tester.pumpWidget(
      RepaintBoundary(
        key: screenshotBoundary,
        child: App(
          throwDetector: throwDetector,
          localeCubit: cubit,
          audioCubit: audioCubit,
          highScoreRepository: highScore,
          hapticsRepository: haptics,
          bumpersRepository: bumpers,
        ),
      ),
    );
    await tester.pump();
    return cubit;
  }

  Future<void> finishSplash(WidgetTester tester) async {
    await tester.pump(splashDuration);
    await tester.pump();
    await tester.pump(_transition);
  }

  Future<LocaleCubit> pumpHome(
    WidgetTester tester,
    Language language, {
    Size size = const Size(390, 844),
  }) async {
    final cubit = await pumpApp(tester, language, size: size);
    await finishSplash(tester);
    return cubit;
  }

  group('Splash', () {
    for (final language in Language.values) {
      testWidgets('shows the resolved language ${language.name}', (
        tester,
      ) async {
        await pumpApp(tester, language);

        final context = tester.element(find.byType(SplashPage));
        expect(AppLocalizations.of(context).localeName, language.name);
        await finishSplash(tester);
      });
    }

    testWidgets('caps large system text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, Language.en);

      final context = tester.element(find.byType(SplashPage));
      expect(MediaQuery.textScalerOf(context).scale(1), AppSizes.maxTextScale);
      await finishSplash(tester);
    });

    testWidgets('goes to Home with a gyroscope', (tester) async {
      await pumpApp(tester, Language.en);
      await finishSplash(tester);

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
    });

    testWidgets('goes to No motion sensor without an accelerometer', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Language.en,
        missingSensors: {MotionSensor.accelerometer},
      );
      await finishSplash(tester);

      final page = tester.widget<NoMotionSensorPage>(
        find.byType(NoMotionSensorPage),
      );
      expect(page.missing, {MotionSensor.accelerometer});
      expect(find.byType(SplashPage), findsNothing);
      expect(audio.played, [Sound.splash, Sound.noMotionSensor]);
    });

    testWidgets('plays the jingle when the logo appears', (tester) async {
      await pumpApp(tester, Language.en);
      expect(audio.played, isEmpty);

      await tester.pump(logoDelay);
      expect(audio.played, [Sound.splash]);
      await finishSplash(tester);
    });

    testWidgets('the logo is gone before the next page fades in', (
      tester,
    ) async {
      await pumpApp(tester, Language.en);
      await tester.pump(splashDuration - const Duration(milliseconds: 1));

      final logo = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(SplashPage),
          matching: find.byType(Opacity),
        ),
      );
      expect(logo.opacity, 0);
      await finishSplash(tester);
    });

    test('the logo stays a little longer than the jingle', () {
      expect(splashDuration - logoDelay, greaterThan(jingleLength));
    });
  });

  testWidgets('Home plays a sound for each chip, toggle and button', (
    tester,
  ) async {
    await pumpHome(tester, Language.en);
    audio.played.clear();

    await tester.tap(find.byKey(const ValueKey('pins-3')));
    await tester.tap(find.byKey(const ValueKey('frames-2')));
    await tester.tap(find.text('FR'));
    await tester.pump();
    await tester.tap(find.byType(BumpersToggle));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    expect(audio.played, [
      Sound.chipSelect,
      Sound.chipSelect,
      Sound.chipSelect,
      Sound.buttonTap,
      Sound.buttonTap,
    ]);
    await tester.pump(const Duration(milliseconds: 400));
  });

  for (final language in Language.values) {
    testWidgets('Home is localized in ${language.name}', (tester) async {
      await pumpHome(tester, language);
      final context = tester.element(find.byType(Scaffold));
      final text = AppLocalizations.of(context);
      expect(text.localeName, language.name);
      expect(find.text(text.highScore(128)), findsWidgets);
      expect(find.text(text.startGame), findsWidgets);
      expect(find.text(text.bumpers), findsOneWidget);
      expect(tester.widget<CandyCard>(find.byType(CandyCard)).moving, isTrue);
      expect(
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).pulsing,
        isTrue,
      );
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
    expect(find.text('BARRIÈRES'), findsOneWidget);
    expect(tester.widget<LaneView>(find.byType(LaneView)).pins.length, 3);
    expect(tester.takeException(), isNull);
  });

  Future<void> startGame(WidgetTester tester) async {
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    await tester.pump(_transition);
  }

  void registerScreenshotTest() {
    testWidgets('capture PR screenshots', (tester) async {
      for (final (family, asset) in [
        ('LuckiestGuy', 'assets/fonts/luckiest-guy-regular.ttf'),
        ('Fredoka', 'assets/fonts/fredoka-bold.ttf'),
      ]) {
        await tester.runAsync(
          () => (FontLoader(family)..addFont(rootBundle.load(asset))).load(),
        );
      }
      Future<void> capture(String name) async {
        final boundary =
            screenshotBoundary.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final frame = await boundary.toImage(pixelRatio: 2);
          try {
            final png = await frame.toByteData(format: ui.ImageByteFormat.png);
            await Directory(screenshotDirectory).create(recursive: true);
            await File('$screenshotDirectory/$name.png')
                .writeAsBytes(png!.buffer.asUint8List());
          } finally {
            frame.dispose();
          }
        });
      }

      await pumpHome(tester, Language.en);
      await startGame(tester);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      await capture('calibration');
      const confirmedAngle = 0.25;
      throwDetector.aimChanged?.call(confirmedAngle);
      await tester.pump();
      await capture('aim');
      await tester.tap(find.byKey(const ValueKey('confirm-aim')));
      await tester.pump();
      await capture('aim-confirmed');
      throwDetector.detection.complete(
        const ThrowDetection(
          status: DetectionStatus.detected,
          speed: 8.5,
          aimAngle: confirmedAngle,
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 630));
      await capture('result');
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in Language.values) {
    for (final size in [const Size(320, 568), const Size(390, 844)]) {
      testWidgets(
        'live aim fits and disappears after throwing in ${language.name} at ${size.width}',
        (tester) async {
          final semantics = tester.ensureSemantics();
          try {
            await pumpHome(tester, language, size: size);
            expect(find.byType(AimArrow), findsNothing);
            await startGame(tester);
            expect(tester.takeException(), isNull);
            final text = AppLocalizations.of(
              tester.element(find.byType(ThrowSetupView)),
            );
            expect(find.text(text.swingGrip), findsOneWidget);
            expect(find.byType(BallWeightCard), findsOneWidget);

            await tester.tap(find.byType(PrimaryButton).last);
            await tester.pump();
            expect(find.byType(SwingView), findsOneWidget);
            expect(find.byType(ThrowSetupView), findsOneWidget);
            expect(find.byType(LaneView), findsOneWidget);
            expect(find.byType(BallWeightCard), findsNothing);
            expect(tester.takeException(), isNull);
            throwDetector.aimChanged?.call(-0.3);
            await tester.pump();
            final arrow = tester.getRect(find.byType(AimArrow));
            expect((Offset.zero & size).intersect(arrow), arrow);
            final lane = tester.getRect(find.byType(LaneView));
            expect(lane.intersect(arrow), arrow);
            expect(
              arrow.bottom,
              lessThan(tester.getTopLeft(find.byType(SwingView)).dy),
            );
            expect(tester.widget<AimArrow>(find.byType(AimArrow)).angle, -0.3);
            expect(find.byType(PowerBar), findsNothing);
            await tester.tap(find.byKey(const ValueKey('confirm-aim')));
            throwDetector.aimChanged?.call(0.4);
            await tester.pump();
            expect(find.text(text.aimLocked), findsOneWidget);
            expect(tester.widget<AimArrow>(find.byType(AimArrow)).angle, -0.3);
            expect(tester.widget<PowerBar>(find.byType(PowerBar)).power, 0);
            throwDetector.speedChanged?.call(4.5);
            await tester.pump();
            expect(tester.widget<PowerBar>(find.byType(PowerBar)).power, 0.5);
            throwDetector.speedChanged?.call(8.5);
            await tester.pump();
            final swingMeter = tester.getRect(find.byType(PowerBar));
            expect((Offset.zero & size).intersect(swingMeter), swingMeter);
            throwDetector.detection.complete(
              const ThrowDetection(
                status: DetectionStatus.detected,
                speed: 8.5,
              ),
            );
            await tester.pump();
            await tester.pump();
            expect(find.byType(ResultView), findsOneWidget);
            expect(find.text(text.throwPower), findsOneWidget);
            final meterRect = tester.getRect(find.byType(PowerBar));
            expect(
              tester.getSize(find.byKey(const ValueKey('power-track'))).height,
              lessThan(meterRect.height),
            );
            expect(
              meterRect.left,
              greaterThanOrEqualTo(tester.getRect(find.byType(InfoChip)).right),
            );
            expect(meterRect.right, lessThanOrEqualTo(size.width));
            expect(meterRect.center.dy, lessThan(size.height / 8));
            expect(
              tester.widget<PowerBar>(find.byType(PowerBar)).power,
              closeTo(8.5 / 9, 1e-9),
            );
            expect(find.byType(AimArrow), findsNothing);
            await tester.pump(throwDuration + _transition);
            expect(tester.takeException(), isNull);
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  }

  for (final language in Language.values) {
    testWidgets(
      'finishes, replays and returns Home with the record in ${language.name}',
      (tester) async {
        await pumpHome(tester, language);
        highScore.score = 0;
        await tester.tap(find.byKey(const ValueKey('pins-1')));
        await tester.tap(find.byKey(const ValueKey('frames-1')));
        await tester.pump();
        await startGame(tester);

        for (var game = 0; game < 2; game++) {
          for (var ball = 0; ball < 3; ball++) {
            expect(find.byType(ThrowSetupView), findsOneWidget);
            await tester.tap(find.byType(PrimaryButton));
            await tester.pump();
            expect(find.byType(SwingView), findsOneWidget);
            throwDetector.detection.complete(
              const ThrowDetection(
                status: DetectionStatus.detected,
                speed: 8.5,
              ),
            );
            await tester.pump();
            await tester.pump();
            expect(find.byType(ResultView), findsOneWidget);
            await tester.pump(throwDuration);
            await tester.pump(_transition);
            await tester.tap(find.byType(PrimaryButton));
            await tester.pump();
            await tester.pump();
          }
          expect(find.byType(GameOverPage), findsOneWidget);
          final page = tester.widget<GameOverPage>(find.byType(GameOverPage));
          expect(page.result.finalScore, 3);
          expect(
            page.result.settings,
            GameSettings(pinCount: 1, frameCount: 1),
          );
          final text = AppLocalizations.of(
            tester.element(find.byType(GameOverPage)),
          );
          expect(
            find.text(text.newHighScore),
            game == 0 ? findsWidgets : findsNothing,
          );
          if (game == 0) {
            await tester.tap(find.byType(PrimaryButton));
            await tester.pump();
          }
        }
        await tester.binding.handlePopRoute();
        await tester.pump();
        expect(find.byType(GameOverPage), findsOneWidget);
        await tester.tap(find.byType(SecondaryButton));
        await tester.pump();
        await tester.pump(_transition);
        expect(find.byType(GamePage), findsNothing);
        expect(find.byType(HomePage), findsOneWidget);
        final text = AppLocalizations.of(tester.element(find.byType(HomePage)));
        expect(find.text(text.highScore(3)), findsWidgets);
        expect(highScore.score, 3);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('bumpers toggle and selected settings reach Game', (
    tester,
  ) async {
    await pumpHome(tester, Language.en);
    await tester.tap(find.byKey(const ValueKey('pins-7')));
    await tester.tap(find.byKey(const ValueKey('frames-2')));
    await tester.tap(find.byType(BumpersToggle));
    await tester.pump();
    expect(tester.widget<LaneView>(find.byType(LaneView)).bumpers, isFalse);
    await startGame(tester);
    expect(
      tester.widget<GamePage>(find.byType(GamePage)).settings,
      GameSettings(pinCount: 7, frameCount: 2, bumpers: false),
    );
    final lane = tester.widget<LaneView>(find.byType(LaneView).last);
    expect(lane.pins.length, 7);
    expect(lane.bumpers, isFalse);
    expect(find.byKey(const ValueKey('frame-1')), findsOneWidget);
    expect(find.text('Frame 1 : Ball 1'), findsWidgets);
    Navigator.of(tester.element(find.byType(GamePage))).pop();
    await tester.pump();
    await tester.pump(_transition);
    expect(tester.widget<LaneView>(find.byType(LaneView)).pins.length, 7);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Throw setup picks a ball and throws it', (tester) async {
    await pumpHome(tester, Language.en);
    await startGame(tester);
    audio.played.clear();

    await tester.tap(find.byKey(const ValueKey('weight-heavy')));
    await tester.pump();
    expect(
      tester.widget<OptionChip>(find.byKey(const ValueKey('weight-heavy'))),
      isA<OptionChip>().having((chip) => chip.selected, 'selected', isTrue),
    );
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    expect(audio.played, [Sound.chipSelect, Sound.buttonTap, Sound.swingStart]);
    expect(find.text('Throw!'), findsNothing);
    expect(find.byType(SwingView), findsOneWidget);
  });

  testWidgets('Home shows the saved bumpers and saves a change', (
    tester,
  ) async {
    await pumpApp(tester, Language.en, savedBumpers: false);
    await finishSplash(tester);
    expect(
      tester.widget<BumpersToggle>(find.byType(BumpersToggle)).value,
      isFalse,
    );

    await tester.tap(find.byType(BumpersToggle));
    await tester.pump();

    expect(bumpers.bumpers, isTrue);
  });

  for (final language in Language.values) {
    testWidgets('Swing is localized in ${language.name} and cancels', (
      tester,
    ) async {
      await pumpHome(tester, language);
      await startGame(tester);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      final text = AppLocalizations.of(tester.element(find.byType(SwingView)));
      final title = tester.widget<WaveText>(find.byType(WaveText));
      expect(title.text, text.aimCalibrationTitle);
      expect(title.delay, Duration.zero);
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.bySemanticsLabel(text.aimCalibrationTitle)),
        isSemantics(label: text.aimCalibrationTitle, isLiveRegion: true),
      );
      semantics.dispose();
      expect(find.text(text.aimCalibrating), findsWidgets);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byKey(const ValueKey('confirm-aim')), findsNothing);
      expect(tester.widget<AimArrow>(find.byType(AimArrow)).ready, isFalse);
      final arrow = find.descendant(
        of: find.byType(AimArrow),
        matching: find.byType(Visibility),
      );
      expect(tester.widget<Visibility>(arrow).visible, isFalse);
      throwDetector.aimChanged?.call(0.3);
      await tester.pump();
      expect(tester.widget<Visibility>(arrow).visible, isTrue);
      expect(find.text(text.aimReady), findsWidgets);
      expect(find.byKey(const ValueKey('confirm-aim')), findsOneWidget);
      expect(find.byType(WaveText), findsNothing);
      expect(tester.widget<AimArrow>(find.byType(AimArrow)).angle, 0.3);
      expect(tester.widget<AimArrow>(find.byType(AimArrow)).ready, isTrue);
      expect(find.text(text.aimInstructions), findsOneWidget);
      expect(find.widgetWithText(SecondaryButton, text.cancel), findsWidgets);
      expect(tester.takeException(), isNull);
      audio.played.clear();

      await tester.tap(find.text(text.cancel).last);
      await tester.pump();

      expect(audio.played, [Sound.swingCancel]);
      expect(find.byType(SwingView), findsNothing);
      expect(find.byType(ThrowSetupView), findsOneWidget);
    });
  }

  for (final language in Language.values) {
    testWidgets('a detected throw shows Result in ${language.name}', (
      tester,
    ) async {
      await pumpHome(tester, language);
      await startGame(tester);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      audio.played.clear();

      throwDetector.detection.complete(
        const ThrowDetection(status: DetectionStatus.detected, speed: 8.5),
      );
      await tester.pump();
      await tester.pump();

      final text = AppLocalizations.of(tester.element(find.byType(ResultView)));
      expect(find.text(text.frameBall(1, 1)), findsWidgets);
      expect(audio.played, [Sound.throwRelease, Sound.ballRoll]);
      // The button only works once the card has risen in after the hero text
      await tester.tap(find.byType(PrimaryButton), warnIfMissed: false);
      await tester.pump();
      expect(find.byType(ResultView), findsOneWidget);
      await tester.pump(throwDuration);
      await tester.pump(_transition);
      expect(audio.played, contains(Sound.pinHit));
      expect(haptics.knocks, 1);
      final label = find.descendant(
        of: find.byType(PrimaryButton),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              [text.nextBall, text.nextFrame].contains(widget.data),
        ),
      );
      expect(label, findsWidgets);
      expect(tester.takeException(), isNull);
      final strike = find.text(text.nextFrame).evaluate().isNotEmpty;

      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();

      expect(find.byType(ThrowSetupView), findsOneWidget);
      expect(
        find.text(strike ? text.frameBall(2, 1) : text.frameBall(1, 2)),
        findsWidgets,
      );
    });

    testWidgets('a missed throw shows Throw not detected in ${language.name}', (
      tester,
    ) async {
      await pumpHome(tester, language);
      await startGame(tester);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      throwDetector.aimChanged?.call(0.3);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('confirm-aim')));
      await tester.pump();
      audio.played.clear();

      throwDetector.detection.complete(
        const ThrowDetection(status: DetectionStatus.notDetected),
      );
      await tester.pump();
      await tester.pump();

      final context = tester.element(find.byType(ThrowNotDetectedView));
      final text = AppLocalizations.of(context);
      expect(audio.played, [Sound.throwNotDetected]);
      expect(
        tester.widget<WaveText>(find.byType(WaveText)).text,
        text.notDetectedTitle,
      );
      for (final tip in [
        text.notDetectedTipSwing,
        text.notDetectedTipStrong,
        text.notDetectedTipTiming,
      ]) {
        expect(find.text(tip), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      audio.played.clear();

      await tester.tap(find.text(text.tryAgain).last);
      await tester.pump();

      expect(audio.played, [Sound.buttonTap, Sound.swingStart]);
      expect(find.byType(SwingView), findsOneWidget);
      expect(tester.widget<AimArrow>(find.byType(AimArrow)).ready, isFalse);
      expect(find.byKey(const ValueKey('confirm-aim')), findsNothing);

      throwDetector.aimChanged?.call(-0.2);
      await tester.pump();

      expect(tester.widget<AimArrow>(find.byType(AimArrow)).angle, -0.2);
      expect(find.text(text.aimInstructions), findsOneWidget);
      expect(find.byKey(const ValueKey('confirm-aim')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in Language.values) {
    for (final fell in [true, false]) {
      testWidgets(
        'a ball without a pin shows ${fell ? 'GUTTER' : 'MISS'} in ${language.name}',
        (tester) async {
          // A fallen ball needs the bumpers off, a miss needs one pin on the lane
          await pumpApp(tester, language, savedBumpers: !fell);
          await finishSplash(tester);
          if (!fell) await tester.tap(find.byKey(const ValueKey('pins-1')));
          await startGame(tester);
          await tester.tap(find.byType(PrimaryButton));
          await tester.pump();
          audio.played.clear();

          throwDetector.detection.complete(
            const ThrowDetection(
              status: DetectionStatus.detected,
              speed: 8.5,
              aimAngle: _offLaneAim,
            ),
          );
          await tester.pump();
          await tester.pump();
          await tester.pump(throwDuration);
          await tester.pump(_transition);

          final text = AppLocalizations.of(
            tester.element(find.byType(ResultView)),
          );
          expect(find.text(fell ? text.gutter : text.miss), findsWidgets);
          expect(find.text(fell ? text.miss : text.gutter), findsNothing);
          expect(audio.played, contains(Sound.noPins));
          expect(audio.played, isNot(contains(Sound.pinHit)));
          expect(haptics.knocks, 0);
        },
      );
    }
  }

  testWidgets('leaving the app during Swing goes back to Throw setup', (
    tester,
  ) async {
    await pumpHome(tester, Language.en);
    await startGame(tester);
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.byType(ThrowSetupView), findsOneWidget);
  });

  testWidgets('a lost gyroscope during Swing shows No motion sensor', (
    tester,
  ) async {
    await pumpHome(tester, Language.en);
    await startGame(tester);
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    audio.played.clear();

    throwDetector.detection.completeError(
      const MotionSensorUnavailableException({MotionSensor.gyroscope}),
    );
    await tester.pump();
    await tester.pump(_transition);

    expect(audio.played, [Sound.noMotionSensor]);
    final page = tester.widget<NoMotionSensorPage>(
      find.byType(NoMotionSensorPage),
    );
    expect(page.missing, {MotionSensor.gyroscope});
    expect(find.byType(GamePage), findsNothing);
  });

  testWidgets('the Home chip leaves Game at once before the first ball', (
    tester,
  ) async {
    await pumpHome(tester, Language.en);
    await startGame(tester);
    audio.played.clear();

    await tester.tap(find.byKey(const ValueKey('home')));
    await tester.pump();
    await tester.pump(_transition);

    expect(audio.played, [Sound.buttonTap]);
    expect(find.byType(GamePage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('back does not leave Game', (tester) async {
    await pumpHome(tester, Language.en);
    await startGame(tester);

    await tester.binding.handlePopRoute();
    await tester.pump(_transition);

    expect(find.byType(GamePage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  for (final language in Language.values) {
    testWidgets('Throw setup is localized in ${language.name}', (tester) async {
      await pumpHome(tester, language);
      await startGame(tester);
      final context = tester.element(find.byType(GamePage));
      final text = AppLocalizations.of(context);
      expect(find.text(text.frameBall(1, 1)), findsWidgets);
      expect(find.text(text.ballWeight), findsOneWidget);
      expect(find.text(text.ballMedium), findsOneWidget);
      expect(find.text(text.throwBall), findsWidgets);
      expect(find.text(text.ballMediumInfo), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('weight-heavy')));
      await tester.pump();
      expect(find.text(text.ballMediumInfo), findsNothing);
      expect(find.text(text.ballHeavyInfo), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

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

  testWidgets('the lane runs to the bottom of Home and Throw setup', (
    tester,
  ) async {
    const phone = Size(402, 874);
    tester.view.padding = FakeViewPadding(
      top: 62 * tester.view.devicePixelRatio,
      bottom: 34 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetPadding);
    await pumpHome(tester, Language.en, size: phone);
    expect(tester.getRect(find.byType(LaneView)).bottom, phone.height);

    await startGame(tester);
    expect(tester.getRect(find.byType(LaneView).last).bottom, phone.height);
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
      expect(onScreen(find.byType(BumpersToggle)), isTrue);
      expect(onScreen(find.text('Jouer').last), isTrue);
      expect(tester.takeException(), isNull);

      await startGame(tester);
      expect(find.byType(Scrollable), findsNothing);
      for (final weight in BallWeight.values) {
        final chip = find.byKey(ValueKey('weight-${weight.name}'));
        expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
        expect(onScreen(chip), isTrue);
      }
      expect(onScreen(find.byType(ScorecardView)), isTrue);
      expect(onScreen(find.text('Lance !').last), isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  if (screenshotDirectory.isNotEmpty) registerScreenshotTest();
}
