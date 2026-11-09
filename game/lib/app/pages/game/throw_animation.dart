import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/ball_style.dart';
import 'package:game/app/pages/game/hero_pop.dart';
import 'package:game/app/widgets/lane_drawing.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_result.dart';

const Duration throwDuration = Duration(milliseconds: 3_200);

const double _rollEnd = 0.40;
const double _ballFadeEnd = 0.47;
const double _toppleEnd = 0.58;
const double _slideEnd = 0.86;

/// The back row fades 3 rows later, so it is still gone by the end.
const double _pinFadeEnd = 0.92;
const double _heroAt = 0.44;

const Duration _rowDelay = Duration(milliseconds: 70);

/// [_rowDelay] on the controller's 0 to 1 scale.
final double _rowShift =
    _rowDelay.inMilliseconds / throwDuration.inMilliseconds;

const double _ballStartAlong = 0.06;
const double _ballFadeAlong = 0.95;
const double _rollTurn = -300 * pi / 180;
const double _fadeTurn = -340 * pi / 180;
const Curve _rollCurve = Cubic(0.3, 0.1, 0.5, 1);

const double _toppleAngle = 84 * pi / 180;
const double _restAngle = 92 * pi / 180;

const double _toppleShift = 0.04;
const double _restShift = 0.06;

const double _releaseScale = 1.18;
const double _popEnd = 0.06;

const double _trailGap = 0.012;
const List<double> _trailOpacities = [0.3, 0.18, 0.08];

const double _shakeEnd = 0.48;

const double _shakeSize = 0.02;
const int _shakeCount = 5;

const double _burstEnd = 0.52;

const double _burstSize = 0.35;
const int _sparkCount = 10;

const double _hopHeight = 0.35;

const double _wobbleAngle = 8 * pi / 180;
const double _wobbleEnd = 0.75;
const int _wobbleCount = 4;

const double _wobbleReach = 1.1;

class ThrowAnimation extends StatefulWidget {
  const ThrowAnimation({
    super.key,
    required this.standingPins,
    required this.knockedPins,
    required this.ballLine,
    required this.weight,
    this.laneGuides = false,
    this.heroText,
    this.onRelease,
    this.onPinsReached,
    this.onHeroShown,
  });

  final List<PinSpot> standingPins;

  final Set<int> knockedPins;

  final BallLine ballLine;
  final BallWeight weight;
  final bool laneGuides;

  /// Pops over the lane as the pins fall. None for a plain ball.
  final String? heroText;
  final VoidCallback? onRelease;
  final VoidCallback? onPinsReached;
  final VoidCallback? onHeroShown;

  @override
  State<ThrowAnimation> createState() => _ThrowAnimationState();
}

class _ThrowAnimationState extends State<ThrowAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _pinsReached = false;
  var _heroShown = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: throwDuration)
      ..addListener(_notify)
      ..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onRelease?.call();
    });
  }

  void _notify() {
    final progress = _controller.value;
    if (!_pinsReached && progress >= _rollEnd) {
      _pinsReached = true;
      widget.onPinsReached?.call();
    }
    if (!_heroShown && progress >= _heroAt) {
      _heroShown = true;
      widget.onHeroShown?.call();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heroText = widget.heroText;
    return SizedBox.expand(
      child: CustomPaint(
        painter: _ThrowPainter(
          progress: _controller,
          standingPins: widget.standingPins,
          knockedPins: widget.knockedPins,
          ballLine: widget.ballLine,
          weight: widget.weight,
          laneGuides: widget.laneGuides,
        ),
        // Hero text that pops over the pins as they fall
        child: heroText == null
            ? null
            : HeroPop(heroText, progress: _controller),
      ),
    );
  }
}

class _ThrowPainter extends CustomPainter {
  _ThrowPainter({
    required this.progress,
    required this.standingPins,
    required this.knockedPins,
    required this.ballLine,
    required this.weight,
    required this.laneGuides,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<PinSpot> standingPins;
  final Set<int> knockedPins;
  final BallLine ballLine;
  final BallWeight weight;
  final bool laneGuides;

  bool get _isHit => knockedPins.isNotEmpty;

  @override
  void paint(Canvas canvas, Size size) {
    final lane = LaneDrawing(size);
    final t = progress.value;
    canvas.save();
    if (_isHit) _shake(canvas, size, t);
    lane.paintLane(canvas);
    if (laneGuides) lane.paintBumpers(canvas);
    for (final pin in standingPins) {
      lane.paintPinSpot(canvas, pin);
    }

    final ball = _ballAt(t, lane);
    final farFirst = [...standingPins]..sort((a, b) => b.row.compareTo(a.row));
    // Pins farther down the lane than the ball, so the ball passes in front
    for (final pin in farFirst.where((pin) => lane.alongOf(pin) > ball.along)) {
      _paintPin(canvas, lane, pin, t);
    }
    _paintBall(canvas, lane, t);
    // Pins nearer than the ball, so they hide it as it reaches them
    for (final pin in farFirst.where(
      (pin) => lane.alongOf(pin) <= ball.along,
    )) {
      _paintPin(canvas, lane, pin, t);
    }
    if (_isHit) _paintBurst(canvas, lane, t);
    canvas.restore();
  }

  void _shake(Canvas canvas, Size size, double t) {
    final shake = _segment(t, _rollEnd, _shakeEnd);
    if (shake <= 0 || shake >= 1) return;
    final wave = shake * _shakeCount * 2 * pi;
    final reach = size.width * _shakeSize * (1 - shake);
    canvas.translate(sin(wave) * reach, cos(wave) * reach / 2);
  }

  void _paintBall(Canvas canvas, LaneDrawing lane, double t) {
    if (t < _rollEnd) {
      for (var i = 0; i < _trailOpacities.length; i++) {
        final earlier = t - (i + 1) * _trailGap;
        if (earlier <= 0) break;
        final ghost = _ballAt(earlier, lane);
        lane.paintBall(
          canvas,
          across: ghost.across,
          along: ghost.along,
          color: weight.color,
          turn: ghost.turn,
          scale: weight.size,
          opacity: _trailOpacities[i],
        );
      }
    }
    final ball = _ballAt(t, lane);
    final pop = Curves.easeOutBack.transform(_segment(t, 0, _popEnd));
    lane.paintBall(
      canvas,
      across: ball.across,
      along: ball.along,
      color: weight.color,
      turn: ball.turn,
      scale: weight.size * _lerp(_releaseScale, 1, pop),
      opacity: ball.opacity,
    );
  }

  void _paintBurst(Canvas canvas, LaneDrawing lane, double t) {
    final burst = _segment(t, _rollEnd, _burstEnd);
    if (burst <= 0 || burst >= 1) return;
    final along = lane.alongOfRow(0);
    final size = lane.widthAt(along) * _burstSize;
    final contact = lane.project(ballLine.end, along).translate(0, -size / 3);
    final spread = Curves.easeOut.transform(burst);
    final fade = 1 - burst;

    canvas.drawCircle(
      contact,
      size * (0.3 + 0.7 * spread),
      Paint()
        ..color = AppColors.teal500.withValues(alpha: fade * 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.1 * fade,
    );
    final spark = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size * 0.07 * fade;
    for (var i = 0; i < _sparkCount; i++) {
      final angle = 2 * pi * i / _sparkCount;
      final direction = Offset(cos(angle), sin(angle));
      final inner = size * (0.4 + 0.8 * spread);
      spark.color = (i.isEven ? AppColors.coral : AppColors.teal500).withValues(
        alpha: fade,
      );
      canvas.drawLine(
        contact + direction * inner,
        contact + direction * (inner + size * 0.3 * fade),
        spark,
      );
    }
  }

  ({double across, double along, double turn, double opacity}) _ballAt(
    double t,
    LaneDrawing lane,
  ) {
    final headAlong = lane.alongOfRow(0);
    if (t <= _rollEnd) {
      final roll = _rollCurve.transform(t / _rollEnd);
      return (
        across: _lerp(ballLine.start, ballLine.end, roll),
        along: _lerp(_ballStartAlong, headAlong, roll),
        turn: _rollTurn * roll,
        opacity: 1,
      );
    }
    final fade = _segment(t, _rollEnd, _ballFadeEnd);
    final through =
        (_ballFadeAlong - headAlong) / (headAlong - _ballStartAlong);
    return (
      across: _lerp(
        ballLine.end,
        ballLine.end + (ballLine.end - ballLine.start) * through,
        fade,
      ),
      along: _lerp(headAlong, _ballFadeAlong, fade),
      turn: _lerp(_rollTurn, _fadeTurn, fade),
      opacity: 1 - fade,
    );
  }

  void _paintPin(Canvas canvas, LaneDrawing lane, PinSpot pin, double t) {
    final side = lane.acrossOf(pin) >= ballLine.end ? 1.0 : -1.0;
    final local = t - pin.row * _rowShift;
    if (!knockedPins.contains(pin.number)) {
      lane.paintPin(canvas, pin, angle: side * _wobbleAt(pin, local));
      return;
    }
    final toppleLinear = _segment(local, _rollEnd, _toppleEnd);
    final topple = Curves.easeOutCubic.transform(toppleLinear);
    final slide = Curves.easeIn.transform(
      _segment(local, _toppleEnd, _slideEnd),
    );
    final fade = Curves.easeIn.transform(
      _segment(local, _slideEnd, _pinFadeEnd),
    );
    lane.paintPin(
      canvas,
      pin,
      angle: side * _lerp(_lerp(0, _toppleAngle, topple), _restAngle, slide),
      shift: side * _lerp(_lerp(0, _toppleShift, topple), _restShift, slide),
      lift: _hopHeight * sin(pi * toppleLinear),
      opacity: 1 - fade,
    );
  }

  double _wobbleAt(PinSpot pin, double t) {
    final wobble = _segment(t, _rollEnd, _wobbleEnd);
    if (wobble <= 0 || wobble >= 1 || !_isNextToKnocked(pin)) return 0;
    return _wobbleAngle * sin(wobble * _wobbleCount * 2 * pi) * (1 - wobble);
  }

  bool _isNextToKnocked(PinSpot pin) => standingPins.any(
    (other) =>
        knockedPins.contains(other.number) &&
        _distance(pin, other) <= _wobbleReach,
  );

  @override
  bool shouldRepaint(_ThrowPainter old) =>
      old.progress != progress ||
      old.standingPins != standingPins ||
      old.knockedPins != knockedPins ||
      old.ballLine != ballLine ||
      old.weight != weight ||
      old.laneGuides != laneGuides;
}

double _distance(PinSpot a, PinSpot b) {
  final across = a.x - b.x;
  final along = (a.row - b.row) * sqrt(3) / 2;
  return sqrt(across * across + along * along);
}

double _lerp(double from, double to, double fraction) =>
    from + (to - from) * fraction;

double _segment(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);
