import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/splash/splash_cubit.dart';
import 'package:game/app/pages/splash/splash_state.dart';
import 'package:game/domain/entities/throw_detection.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

const Duration _splashTime = Duration(milliseconds: 10);

class _FakeThrowDetectorRepository implements ThrowDetectorRepository {
  _FakeThrowDetectorRepository({this.found = true, this.fails = false});

  final bool found;
  final bool fails;

  @override
  Future<bool> hasGyroscope() async {
    if (fails) throw Exception('sensor error');
    return found;
  }

  @override
  Future<ThrowDetection> detectThrow({void Function(double angle)? onAim}) =>
      throw UnimplementedError();

  @override
  void cancelDetection() {}
}

SplashCubit _cubit({
  ThrowDetectorRepository? throwDetector,
  Future<void>? languageSet,
}) => SplashCubit(
  throwDetector: throwDetector ?? _FakeThrowDetectorRepository(),
  languageSet: languageSet ?? Future<void>.value(),
  splashTime: _splashTime,
);

void main() {
  group('SplashCubit', () {
    test('starts loading', () {
      expect(_cubit().state, const SplashLoading());
    });

    blocTest<SplashCubit, SplashState>(
      'is ready when the gyroscope is found',
      build: _cubit,
      act: (cubit) => cubit.start(),
      expect: () => [const SplashReady()],
    );

    blocTest<SplashCubit, SplashState>(
      'shows no gyroscope when none is found',
      build: () =>
          _cubit(throwDetector: _FakeThrowDetectorRepository(found: false)),
      act: (cubit) => cubit.start(),
      expect: () => [const SplashNoGyroscope()],
    );

    blocTest<SplashCubit, SplashState>(
      'shows no gyroscope when the check fails',
      build: () =>
          _cubit(throwDetector: _FakeThrowDetectorRepository(fails: true)),
      act: (cubit) => cubit.start(),
      expect: () => [const SplashNoGyroscope()],
    );

    test('waits for the splash time', () async {
      final cubit = SplashCubit(
        throwDetector: _FakeThrowDetectorRepository(),
        languageSet: Future<void>.value(),
        splashTime: const Duration(milliseconds: 200),
      );
      unawaited(cubit.start());

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cubit.state, const SplashLoading());
      await cubit.close();
    });

    test('waits for the language', () async {
      final language = Completer<void>();
      final cubit = _cubit(languageSet: language.future);
      final started = cubit.start();

      await Future<void>.delayed(_splashTime * 5);
      expect(cubit.state, const SplashLoading());

      language.complete();
      await started;
      expect(cubit.state, const SplashReady());
    });

    test('emits nothing once closed', () async {
      final language = Completer<void>();
      final cubit = _cubit(languageSet: language.future);
      final started = cubit.start();

      await cubit.close();
      language.complete();

      await expectLater(started, completes);
      expect(cubit.state, const SplashLoading());
    });
  });
}
