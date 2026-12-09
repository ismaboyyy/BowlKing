import 'dart:async';
import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/widgets/outlined_text.dart';
import 'package:game/app/widgets/phone_drawing.dart';
import 'package:game/app/widgets/wave_text.dart';

const Duration _cycle = Duration(milliseconds: 1_600);

/// Time in the cycle, from 0 to 1, and shake direction: -1 left, 1 right.
const List<(double, double)> _shakes = [
  (0, 0),
  (0.02, -1),
  (0.04, 1),
  (0.06, -1),
  (0.08, 1),
  (0.10, -1),
  (0.12, 1),
  (0.14, 0),
  (0.24, 0),
  (0.26, -1),
  (0.28, 1),
  (0.30, -1),
  (0.32, 1),
  (0.34, -1),
  (0.36, 1),
  (0.38, 0),
  (1, 0),
];

const double _phoneShift = 6;
const double _phoneTilt = 5 * pi / 180;

/// Starts buzzing with the title's first wave, so both move together.
class BuzzingPhone extends StatefulWidget {
  const BuzzingPhone({super.key});

  @override
  State<BuzzingPhone> createState() => _BuzzingPhoneState();
}

class _BuzzingPhoneState extends State<BuzzingPhone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _buzz = AnimationController(
    vsync: this,
    duration: _cycle,
  );
  late final Timer _start;

  @override
  void initState() {
    super.initState();
    _start = Timer(firstWaveDelay, _buzz.repeat);
  }

  @override
  void dispose() {
    _start.cancel();
    _buzz.dispose();
    super.dispose();
  }

  double _shakeAt(double time) {
    for (var i = 1; i < _shakes.length; i++) {
      final (end, to) = _shakes[i];
      if (time > end) continue;
      final (start, from) = _shakes[i - 1];
      return lerpDouble(from, to, (time - start) / (end - start))!;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _buzz,
    builder: (context, child) {
      final shake = _shakeAt(_buzz.value);
      return Transform.translate(
        offset: Offset(_phoneShift * shake, 0),
        child: Transform.rotate(angle: _phoneTilt * shake, child: child),
      );
    },
    child: const _Phone(),
  );
}

class _Phone extends StatelessWidget {
  const _Phone();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: AppSizes.phoneIconSize,
    painter: const _PhonePainter(),
    child: SizedBox.fromSize(
      size: AppSizes.phoneIconSize,
      child: const Center(
        child: OutlinedText(
          '?',
          style: AppTextStyles.title,
          color: AppColors.coral,
          outlineColor: AppColors.white,
          outlineWidth: AppSizes.buttonOutline,
        ),
      ),
    ),
  );
}

class _PhonePainter extends CustomPainter {
  const _PhonePainter();

  @override
  void paint(Canvas canvas, Size size) => PhoneDrawing(size).paintPhone(canvas);

  @override
  bool shouldRepaint(_PhonePainter oldDelegate) => false;
}
