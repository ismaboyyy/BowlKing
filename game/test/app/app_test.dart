import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/app.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/home/home_page.dart';
import 'package:game/app/pages/no_gyroscope/no_gyroscope_page.dart';
import 'package:game/app/pages/splash/splash_cubit.dart';
import 'package:game/app/pages/splash/splash_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/device_locale_repository.dart';
import 'package:game/domain/repositories/locale_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';
import 'package:game/domain/usecases/resolve_locale.dart';

class _FakeThrowDetectorRepository implements ThrowDetectorRepository {
  _FakeThrowDetectorRepository({required this.found});

  final bool found;

  @override
  Future<bool> hasGyroscope() async => found;

  @override
  Future<ThrowDetection> detectThrow() => throw UnimplementedError();

  @override
  void cancelDetection() {}
}

class _FakeLocaleRepository implements LocaleRepository {
  _FakeLocaleRepository(this.saved);

  final Language saved;

  @override
  Future<Language?> readLanguage() async => saved;
}

class _FakeDeviceLocaleRepository implements DeviceLocaleRepository {
  @override
  Language? readDeviceLanguage() => null;
}

Future<void> _pumpApp(
  WidgetTester tester, {
  bool gyroscopeFound = true,
  Language language = Language.en,
}) async {
  final localeCubit = LocaleCubit(
    ResolveLocale(
      localeRepository: _FakeLocaleRepository(language),
      deviceLocaleRepository: _FakeDeviceLocaleRepository(),
    ),
  );
  addTearDown(localeCubit.close);
  await tester.pumpWidget(
    App(
      throwDetector: _FakeThrowDetectorRepository(found: gyroscopeFound),
      localeCubit: localeCubit,
      languageSet: localeCubit.resolve(),
    ),
  );
}

/// Long enough for the page transition; No gyroscope never settles.
const Duration _transition = Duration(milliseconds: 1_000);

Future<void> _finishSplash(WidgetTester tester) async {
  await tester.pump(splashDuration);
  await tester.pump();
  await tester.pump(_transition);
}

void main() {
  group('App', () {
    for (final language in Language.values) {
      testWidgets('shows the resolved language ${language.name}', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await tester.pump();

        final context = tester.element(find.byType(SplashPage));
        expect(AppLocalizations.of(context).localeName, language.name);
        await _finishSplash(tester);
      });
    }

    testWidgets('caps the text scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpApp(tester);

      final context = tester.element(find.byType(SplashPage));
      expect(MediaQuery.textScalerOf(context).scale(1), AppSizes.maxTextScale);
      await _finishSplash(tester);
    });

    testWidgets('goes from the splash to Home with a gyroscope', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _finishSplash(tester);

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
    });

    testWidgets('goes from the splash to No gyroscope without one', (
      tester,
    ) async {
      await _pumpApp(tester, gyroscopeFound: false);
      await _finishSplash(tester);

      expect(find.byType(NoGyroscopePage), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
    });
  });
}
