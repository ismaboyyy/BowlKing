import 'package:flutter/widgets.dart';
import 'package:game/app/theme/app_colors.dart';

const Alignment _glowCenter = Alignment(0, -0.25);
const double _glowRadius = 0.7;
const double _glowLightness = 0.35;

/// The pulse moves the lightness and size this far above and below their rest.
const double _lightnessSwing = 0.25;
const double _radiusSwing = 0.2;

const Duration _pulseHalf = Duration(milliseconds: 2_000);
const double _topBlend = 0.5;
const List<double> _stops = [0, 0.55, 1];

class GlowBackground extends StatefulWidget {
  const GlowBackground({super.key, required this.child, this.pulsing = false});

  final Widget child;
  final bool pulsing;

  @override
  State<GlowBackground> createState() => _GlowBackgroundState();
}

class _GlowBackgroundState extends State<GlowBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _pulseHalf,
  );
  late final CurvedAnimation _breath = CurvedAnimation(
    parent: _pulse,
    curve: Curves.easeInOut,
  );
  late final Animation<double> _lightness = Tween(
    begin: _glowLightness - _lightnessSwing,
    end: _glowLightness + _lightnessSwing,
  ).animate(_breath);
  late final Animation<double> _radius = Tween(
    begin: _glowRadius - _radiusSwing,
    end: _glowRadius + _radiusSwing,
  ).animate(_breath);

  @override
  void initState() {
    super.initState();
    if (widget.pulsing) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      // Background filling the whole screen
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(AppColors.teal500, AppColors.teal700, _topBlend)!,
              AppColors.teal500,
              AppColors.teal700,
            ],
            stops: _stops,
          ),
        ),
        // Glow behind the content, breathing in and out when pulsing
        child: AnimatedBuilder(
          animation: _breath,
          builder: (context, child) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: _glowCenter,
                radius: widget.pulsing ? _radius.value : _glowRadius,
                colors: [
                  AppColors.lighten(
                    AppColors.teal500,
                    widget.pulsing ? _lightness.value : _glowLightness,
                  ),
                  AppColors.teal500.withValues(alpha: 0),
                ],
              ),
            ),
            child: child,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
