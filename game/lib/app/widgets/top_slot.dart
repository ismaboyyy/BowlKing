import 'package:flutter/widgets.dart';
import 'package:game/app/theme/home_sizes.dart';

/// Places a screen's top bar in a [Stack].
class TopSlot extends StatelessWidget {
  const TopSlot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    top: HomeSizes.pagePadding,
    left: HomeSizes.pagePadding,
    right: HomeSizes.pagePadding,
    child: child,
  );
}
