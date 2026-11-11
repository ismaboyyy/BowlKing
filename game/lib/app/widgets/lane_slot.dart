import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_sizes.dart';

/// Places a lane in a [Stack], centered, a bit wider than the screen, from
/// [top] down to the screen's bottom edge. Every screen with a lane uses it.
class LaneSlot extends StatelessWidget {
  const LaneSlot({super.key, required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    top: top,
    bottom: 0,
    left: 0,
    right: 0,
    child: FractionallySizedBox(widthFactor: AppSizes.laneWidth, child: child),
  );
}
