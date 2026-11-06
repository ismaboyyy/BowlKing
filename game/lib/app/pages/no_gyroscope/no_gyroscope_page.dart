import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/fit_content.dart';
import 'package:game/app/widgets/glow_background.dart';
import 'package:game/app/widgets/wave_text.dart';

const Duration _cycle = Duration(milliseconds: 3_200);

const double _stampLanded = 0.72;

const Duration _pulseHalf = Duration(milliseconds: 800);
const double _pulseGrowth = 0.06;

const Duration _swayHalf = Duration(milliseconds: 1_600);
const double _swayTilt = 6 * pi / 180;

const Duration _swayDelay = Duration(milliseconds: 1_000);

const double _swayUpright = 0.5;

const Duration _outerTurn = Duration(milliseconds: 2_000);
const Duration _innerTurn = Duration(milliseconds: 1_400);

final Animatable<double> _ghostOpacity = TweenSequence([
  _step(0, 1, 12),
  _hold(1, 24),
  _step(1, 0, 10),
  _hold(0, 54),
]);

final Animatable<double> _ghostScale = TweenSequence([
  _step(0.7, 1, 12),
  _step(1, 0.85, 34),
  _hold(0.85, 54),
]);

final Animatable<double> _stampOpacity = TweenSequence([
  _hold(0, 48),
  _step(0, 1, 10),
  _hold(1, 42),
]);

final Animatable<double> _stampScale = TweenSequence([
  _hold(2.4, 48),
  _step(2.4, 0.88, 10),
  _step(0.88, 1.07, 7),
  _step(1.07, 1, 7),
  _hold(1, 28),
]);

TweenSequenceItem<double> _step(double from, double to, double weight) =>
    TweenSequenceItem(
      tween: Tween(
        begin: from,
        end: to,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: weight,
    );

TweenSequenceItem<double> _hold(double value, double weight) =>
    TweenSequenceItem(tween: ConstantTween(value), weight: weight);

class NoGyroscopePage extends StatelessWidget {
  const NoGyroscopePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: GlowBackground(
        pulsing: true,
        child: SafeArea(
          child: FitContent(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: AppSizes.gapLarge),
                  // Animated phone showing that no motion sensor was found
                  const _MissingSensorIcon(),
                  const SizedBox(height: AppSizes.gapLarge),
                  // Title that waves letter by letter
                  WaveText(
                    l10n.noGyroscopeTitle,
                    style: AppTextStyles.title,
                    color: AppColors.yellow,
                    outlineColor: AppColors.ink,
                    outlineWidth: AppSizes.titleOutline,
                    shadowColor: AppColors.ink,
                    shadowOffset: AppSizes.textShadow,
                  ),
                  const SizedBox(height: AppSizes.gapSmall),
                  // Card that explains why the game cannot be played
                  CandyCard(
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        l10n.noGyroscopeMessage,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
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

class _MissingSensorIcon extends StatefulWidget {
  const _MissingSensorIcon();

  @override
  State<_MissingSensorIcon> createState() => _MissingSensorIconState();
}

class _MissingSensorIconState extends State<_MissingSensorIcon>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _cycle,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _pulseHalf,
  );
  late final CurvedAnimation _easedPulse = CurvedAnimation(
    parent: _pulse,
    curve: Curves.easeInOut,
  );
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: _swayHalf,
    value: _swayUpright,
  );
  late final Animation<double> _swayAngle = Tween(
    begin: -_swayTilt,
    end: _swayTilt,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(_sway);

  Timer? _swayStart;

  @override
  void initState() {
    super.initState();
    _controller.animateTo(_stampLanded).then((_) {
      if (!mounted) return;
      _pulse.repeat(reverse: true);
      _swayStart = Timer(_swayDelay, () => _sway.repeat(reverse: true));
    });
  }

  @override
  void dispose() {
    _swayStart?.cancel();
    _controller.dispose();
    _easedPulse.dispose();
    _pulse.dispose();
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _swayAngle,
      builder: (context, child) =>
          Transform.rotate(angle: _swayAngle.value, child: child),
      child: CustomPaint(
        size: AppSizes.phoneIconSize,
        painter: _MissingSensorPainter(_controller, _easedPulse),
      ),
    );
  }
}

const double _border = 4;
const double _bodyRadius = 18;
const double _screenInset = 11;
const double _screenRadius = 10;

const double _stampRadius = 20;
const double _stampRing = 3;
const Offset _stampShadow = Offset(0, 3);
const Size _barSize = Size(18, 6);

const double _outerRingRadius = 26;
const double _innerRingRadius = 16;
const double _ringStroke = 2.5;
const int _outerDashes = 12;
const int _innerDashes = 8;

/// The ghost rings are faint so they read as a search, not as the result.
const double _ringOpacity = 0.6;

const double _screenLightness = 0.4;
const double _screenShade = 0.06;
const double _stampShade = 0.3;

class _MissingSensorPainter extends CustomPainter {
  _MissingSensorPainter(this.progress, this.pulse)
    : super(repaint: Listenable.merge([progress, pulse]));

  final Animation<double> progress;

  /// 0 to 1 and back once the stamp has landed, 0 before.
  final Animation<double> pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Offset.zero & size;
    // Outer edge of the phone
    canvas.drawRRect(
      RRect.fromRectAndRadius(outline, const Radius.circular(_bodyRadius)),
      Paint()..color = AppColors.white,
    );
    // Phone body inside the edge
    final body = outline.deflate(_border);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        body,
        const Radius.circular(_bodyRadius - _border),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.teal700, AppColors.ink],
        ).createShader(body),
    );
    // Phone screen, where the search rings and the stamp appear
    final screen = outline.deflate(_screenInset);
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(_screenRadius)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.lighten(AppColors.yellow, _screenLightness),
            AppColors.darken(AppColors.yellow, _screenShade),
          ],
        ).createShader(screen),
    );
    _paintGhost(canvas, screen.center);
    _paintStamp(canvas, screen.center);
  }

  void _paintGhost(Canvas canvas, Offset center) {
    final opacity = _ghostOpacity.evaluate(progress);
    if (opacity == 0) return;
    final elapsed = _cycle * progress.value;
    final scale = _ghostScale.evaluate(progress);
    final paint = Paint()
      ..color = AppColors.ink.withValues(alpha: opacity * _ringOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _ringStroke
      ..strokeCap = StrokeCap.round;
    _paintDashedRing(
      canvas,
      center,
      _outerRingRadius * scale,
      _outerDashes,
      _turnsIn(elapsed, _outerTurn),
      paint,
    );
    _paintDashedRing(
      canvas,
      center,
      _innerRingRadius * scale,
      _innerDashes,
      -_turnsIn(elapsed, _innerTurn),
      paint,
    );
  }

  double _turnsIn(Duration elapsed, Duration turn) =>
      2 * pi * elapsed.inMicroseconds / turn.inMicroseconds;

  void _paintDashedRing(
    Canvas canvas,
    Offset center,
    double radius,
    int dashes,
    double angle,
    Paint paint,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gap = 2 * pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, angle + i * gap, gap / 2, false, paint);
    }
  }

  void _paintStamp(Canvas canvas, Offset center) {
    final opacity = _stampOpacity.evaluate(progress);
    if (opacity == 0) return;
    canvas.saveLayer(
      null,
      Paint()..color = AppColors.black.withValues(alpha: opacity),
    );
    canvas.translate(center.dx, center.dy);
    final scale =
        _stampScale.evaluate(progress) * (1 + _pulseGrowth * pulse.value);
    canvas.scale(scale);
    // Shadow under the stamp
    canvas.drawCircle(
      _stampShadow,
      _stampRadius,
      Paint()..color = AppColors.darken(AppColors.coral, _stampShade),
    );
    // Stamp landing on the screen, then pulsing
    canvas.drawCircle(
      Offset.zero,
      _stampRadius,
      Paint()..color = AppColors.white,
    );
    canvas.drawCircle(
      Offset.zero,
      _stampRadius - _stampRing,
      Paint()..color = AppColors.coral,
    );
    // Bar across the stamp that reads as no
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: _barSize.width,
          height: _barSize.height,
        ),
        Radius.circular(_barSize.height / 2),
      ),
      Paint()..color = AppColors.white,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MissingSensorPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}
