import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/glow_background.dart';
import 'package:game/app/widgets/phone_drawing.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/app/widgets/wave_text.dart';
import 'package:game/domain/entities/sound.dart';

const Duration _pulseCycle = Duration(milliseconds: 1_800);
const double _ringStartScale = 0.55;
const double _ringEndScale = 1.5;
const double _ringStartOpacity = 0.8;

const Duration _swingHalf = Duration(milliseconds: 800);
const double _swingTilt = 38 * pi / 180;

class SwingView extends StatefulWidget {
  const SwingView({super.key});

  @override
  State<SwingView> createState() => _SwingViewState();
}

class _SwingViewState extends State<SwingView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    context.read<AudioCubit>().play(Sound.swingStart);
    _lifecycle = AppLifecycleListener(
      onHide: context.read<GameCubit>().cancelThrow,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _cancel() {
    context.read<AudioCubit>().play(Sound.swingCancel);
    context.read<GameCubit>().cancelThrow();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: FitScreen(
            minHeight: HomeSizes.minHeight,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.all(HomeSizes.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSizes.gapLarge),
                  // Title at the top telling the player to swing now, waving
                  WaveText(
                    text.swingTitle,
                    style: AppTextStyles.hero,
                    color: AppColors.yellow,
                    outlineColor: AppColors.ink,
                    outlineWidth: AppSizes.heroOutline,
                    shadowColor: AppColors.ink,
                    shadowOffset: AppSizes.textShadow,
                  ),
                  // Phone swinging inside rings that pulse out, to show the motion
                  const Expanded(child: Center(child: _SwingingPhone())),
                  // Card with the instruction on how to hold the phone and throw
                  CandyCard(
                    child: Text(
                      text.swingMessage,
                      style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(height: AppSizes.gapLarge),
                  // Button that stops waiting and goes back to the throw setup
                  PrimaryButton(
                    label: text.cancel,
                    pulsing: false,
                    onPressed: _cancel,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwingingPhone extends StatefulWidget {
  const _SwingingPhone();

  @override
  State<_SwingingPhone> createState() => _SwingingPhoneState();
}

class _SwingingPhoneState extends State<_SwingingPhone>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _pulseCycle,
  )..repeat();
  late final AnimationController _swing = AnimationController(
    vsync: this,
    duration: _swingHalf,
  )..repeat(reverse: true);
  late final Animation<double> _swingAngle = Tween(
    begin: -_swingTilt,
    end: _swingTilt,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(_swing);

  @override
  void dispose() {
    _pulse.dispose();
    _swing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: GameSizes.ringDiameter * _ringEndScale,
    child: CustomPaint(
      painter: _PulseRingsPainter(_pulse),
      child: Center(
        child: AnimatedBuilder(
          animation: _swingAngle,
          builder: (context, child) =>
              Transform.rotate(angle: _swingAngle.value, child: child),
          child: CustomPaint(
            size: AppSizes.phoneIconSize,
            painter: const _PhonePainter(),
          ),
        ),
      ),
    ),
  );
}

class _PulseRingsPainter extends CustomPainter {
  _PulseRingsPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Two rings half a cycle apart, so one is always growing out
    _paintRing(canvas, size.center(Offset.zero), progress.value);
    _paintRing(canvas, size.center(Offset.zero), (progress.value + 0.5) % 1);
  }

  void _paintRing(Canvas canvas, Offset center, double cycle) {
    final eased = Curves.easeOut.transform(cycle);
    final scale = _ringStartScale + (_ringEndScale - _ringStartScale) * eased;
    canvas.drawCircle(
      center,
      GameSizes.ringDiameter / 2 * scale,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = GameSizes.ringStroke
        ..color = AppColors.white.withValues(
          alpha: _ringStartOpacity * (1 - eased),
        ),
    );
  }

  @override
  bool shouldRepaint(_PulseRingsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PhonePainter extends CustomPainter {
  const _PhonePainter();

  @override
  void paint(Canvas canvas, Size size) => PhoneDrawing(size).paintPhone(canvas);

  @override
  bool shouldRepaint(_PhonePainter oldDelegate) => false;
}
