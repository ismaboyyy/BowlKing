import 'package:flutter/widgets.dart';

const Duration _fadeDuration = Duration(milliseconds: 500);

class FadeRoute extends PageRouteBuilder<void> {
  FadeRoute(Widget page)
    : super(
        transitionDuration: _fadeDuration,
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}
