import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:game/app/widgets/hero_text.dart';

const double _tilt = -6 * pi / 180;

/// Above the middle of the lane, over the pins.
const Alignment _place = Alignment(0, -0.35);

final Animatable<double> _scale = TweenSequence([
  TweenSequenceItem(tween: ConstantTween(0), weight: 44),
  TweenSequenceItem(
    tween: Tween(
      begin: 0.0,
      end: 1.18,
    ).chain(CurveTween(curve: Curves.easeOut)),
    weight: 10,
  ),
  TweenSequenceItem(
    tween: Tween(
      begin: 1.18,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeOut)),
    weight: 8,
  ),
  TweenSequenceItem(tween: ConstantTween(1), weight: 38),
]);

final Animatable<double> _opacity = TweenSequence([
  TweenSequenceItem(tween: ConstantTween(0), weight: 44),
  TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
  TweenSequenceItem(tween: ConstantTween(1), weight: 38),
  TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 8),
]);

/// [HeroText] that pops in as the pins fall and fades out at the end, on the
/// throw's own [progress].
class HeroPop extends StatelessWidget {
  const HeroPop(this.text, {super.key, required this.progress});

  final String text;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => Align(
    alignment: _place,
    child: AnimatedBuilder(
      animation: progress,
      builder: (context, child) => Opacity(
        opacity: _opacity.evaluate(progress),
        child: Transform.rotate(
          angle: _tilt,
          child: Transform.scale(
            scale: _scale.evaluate(progress),
            child: child,
          ),
        ),
      ),
      child: HeroText(text),
    ),
  );
}
