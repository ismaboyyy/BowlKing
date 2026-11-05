import 'dart:math';

import 'package:flutter/widgets.dart';

/// Lays a screen out at least [minHeight] tall and scales it down to fit, so
/// no screen ever scrolls.
class FitScreen extends StatelessWidget {
  const FitScreen({super.key, required this.minHeight, required this.builder});

  final double minHeight;
  final Widget Function(BuildContext context, Size size) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = max(constraints.maxHeight, minHeight);
      final size = Size(
        constraints.maxWidth * height / constraints.maxHeight,
        height,
      );
      return FittedBox(
        child: SizedBox.fromSize(size: size, child: builder(context, size)),
      );
    },
  );
}
