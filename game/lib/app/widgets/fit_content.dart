import 'package:flutter/widgets.dart';

/// Lays [child] out at the full width with its own height, and scales it down
/// as a whole when it is taller than the screen, so the page never scrolls.
class FitContent extends StatelessWidget {
  const FitContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(width: constraints.maxWidth, child: child),
    ),
  );
}
