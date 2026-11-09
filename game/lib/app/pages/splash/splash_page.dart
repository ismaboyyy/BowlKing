import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_page.dart';
import 'package:game/app/pages/no_gyroscope/no_gyroscope_page.dart';
import 'package:game/app/pages/splash/splash_cubit.dart';
import 'package:game/app/pages/splash/splash_state.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/domain/entities/sound.dart';
import 'package:game/domain/repositories/high_score_repository.dart';
import 'package:game/domain/repositories/lane_guides_repository.dart';
import 'package:game/domain/repositories/throw_detector_repository.dart';

const String studioLogo = 'assets/images/logos/studio-logo.png';

const double _degree = pi / 180;
const double _maxBlur = 8;

const Duration _fadeDuration = Duration(milliseconds: 500);

const Duration logoDelay = Duration(milliseconds: 500);
const Duration _logoReveal = Duration(milliseconds: 440);
const Duration _logoBounce = Duration(milliseconds: 160);
const Duration _logoHold = Duration(milliseconds: 940);
const Duration _logoExit = Duration(milliseconds: 280);
const Duration _logoGone = Duration(milliseconds: 200);

final Animatable<double> _opacity = TweenSequence([
  _hold(0, logoDelay),
  _step(0, 1, _logoReveal),
  _hold(1, _logoBounce * 4 + _logoHold),
  _step(1, 0, _logoExit),
]);

final Animatable<double> _scale = TweenSequence([
  _hold(0.6, logoDelay),
  _step(0.6, 1.08, _logoReveal),
  _step(1.08, 0.97, _logoBounce),
  _step(0.97, 1, _logoBounce),
  _hold(1, _logoHold),
  _step(1, 0.97, _logoBounce),
  _step(0.97, 1.08, _logoBounce),
  _step(1.08, 0.6, _logoExit),
]);

final Animatable<double> _turn = TweenSequence([
  _hold(-4 * _degree, logoDelay),
  _step(-4 * _degree, 1.5 * _degree, _logoReveal),
  _step(1.5 * _degree, -0.5 * _degree, _logoBounce),
  _step(-0.5 * _degree, 0, _logoBounce),
  _hold(0, _logoHold),
  _step(0, -0.5 * _degree, _logoBounce),
  _step(-0.5 * _degree, 1.5 * _degree, _logoBounce),
  _step(1.5 * _degree, -4 * _degree, _logoExit),
]);

final Animatable<double> _blur = TweenSequence([
  _hold(_maxBlur, logoDelay),
  _step(_maxBlur, 0, _logoReveal),
  _hold(0, _logoBounce * 4 + _logoHold),
  _step(0, _maxBlur, _logoExit),
]);

TweenSequenceItem<double> _step(double from, double to, Duration time) =>
    TweenSequenceItem(
      tween: Tween(
        begin: from,
        end: to,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: time.inMilliseconds.toDouble(),
    );

TweenSequenceItem<double> _hold(double value, Duration time) =>
    TweenSequenceItem(
      tween: ConstantTween(value),
      weight: time.inMilliseconds.toDouble(),
    );

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit(
        throwDetector: context.read<ThrowDetectorRepository>(),
        languageSet: context.read<LocaleCubit>().resolve(),
      )..start(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: _navigate,
        child: const _LogoReveal(),
      ),
    );
  }

  void _navigate(BuildContext context, SplashState state) {
    final Widget? next = switch (state) {
      SplashLoading() => null,
      SplashReady() => BlocProvider(
        create: (context) => HomeCubit(
          context.read<HighScoreRepository>(),
          context.read<LaneGuidesRepository>(),
        )..load(),
        child: const HomePage(),
      ),
      SplashNoGyroscope() => const NoGyroscopePage(),
    };
    if (next == null) return;
    if (state is SplashNoGyroscope) {
      context.read<AudioCubit>().play(Sound.noGyroscope);
    }
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: _fadeDuration,
        pageBuilder: (_, _, _) => next,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (_) => false,
    );
  }
}

class _LogoReveal extends StatefulWidget {
  const _LogoReveal();

  @override
  State<_LogoReveal> createState() => _LogoRevealState();
}

class _LogoRevealState extends State<_LogoReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: splashDuration - _logoGone,
  )..forward();
  late final Timer _jingle;

  @override
  void initState() {
    super.initState();
    _jingle = Timer(logoDelay, context.read<AudioCubit>().start);
  }

  @override
  void dispose() {
    _jingle.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.black,
      child: Center(
        // Studio logo coming into focus with a bounce, then leaving the same way
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final blur = _blur.evaluate(_controller);
            return Opacity(
              opacity: _opacity.evaluate(_controller),
              child: Transform.rotate(
                angle: _turn.evaluate(_controller),
                child: Transform.scale(
                  scale: _scale.evaluate(_controller),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: Image.asset(
            studioLogo,
            width: AppSizes.splashLogoWidth,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
