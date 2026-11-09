import 'package:flutter/widgets.dart';
import 'package:game/app/pages/game/throw_animation.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/throw_result.dart';

void main() {
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ThrowAnimationPreview(),
    ),
  );
}

final List<({int pinCount, Set<int> knocked, BallLine line, BallWeight weight})>
_sampleThrows = [
  (
    pinCount: 10,
    knocked: {for (var i = 1; i <= 10; i++) i},
    line: (start: 0.5, end: 0.52),
    weight: BallWeight.heavy,
  ),
  (
    pinCount: 10,
    knocked: {1, 2, 4, 5, 7, 8},
    line: (start: 0.5, end: 0.4),
    weight: BallWeight.medium,
  ),
  (
    pinCount: 10,
    knocked: {3, 6, 10},
    line: (start: 0.5, end: 0.72),
    weight: BallWeight.light,
  ),
  (
    pinCount: 10,
    knocked: {},
    line: (start: 0.5, end: 0.02),
    weight: BallWeight.medium,
  ),
  (
    pinCount: 7,
    knocked: {1, 3, 5, 6, 7},
    line: (start: 0.5, end: 0.56),
    weight: BallWeight.heavy,
  ),
  (
    pinCount: 3,
    knocked: {1, 2},
    line: (start: 0.5, end: 0.44),
    weight: BallWeight.light,
  ),
  (
    pinCount: 1,
    knocked: {1},
    line: (start: 0.5, end: 0.5),
    weight: BallWeight.medium,
  ),
];

class ThrowAnimationPreview extends StatefulWidget {
  const ThrowAnimationPreview({super.key});

  @override
  State<ThrowAnimationPreview> createState() => _ThrowAnimationPreviewState();
}

class _ThrowAnimationPreviewState extends State<ThrowAnimationPreview> {
  var _played = 0;

  @override
  Widget build(BuildContext context) {
    final sample = _sampleThrows[_played % _sampleThrows.length];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _played++),
      child: ColoredBox(
        color: AppColors.white,
        child: SafeArea(
          child: ThrowAnimation(
            key: ValueKey(_played),
            standingPins: PinLayout(sample.pinCount).spots,
            knockedPins: sample.knocked,
            ballLine: sample.line,
            weight: sample.weight,
          ),
        ),
      ),
    );
  }
}
