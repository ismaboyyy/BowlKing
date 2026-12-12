import 'package:flutter/widgets.dart';
import 'package:game/app/theme/home_sizes.dart';

/// Places a screen's bottom controls in a [Stack], above the bottom safe area.
class BottomSlot extends StatelessWidget {
  const BottomSlot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    bottom: HomeSizes.pagePadding + MediaQuery.paddingOf(context).bottom,
    left: HomeSizes.pagePadding,
    right: HomeSizes.pagePadding,
    child: child,
  );
}
