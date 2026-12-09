import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/outlined_text.dart';

/// The pop shape of `bkPop` in animations.css: overshoot, then settle.
final Animatable<double> _pop = TweenSequence([
  TweenSequenceItem(
    tween: Tween(
      begin: 0.0,
      end: HomeSizes.logoPopOvershoot,
    ).chain(CurveTween(curve: Curves.easeOut)),
    weight: 10,
  ),
  TweenSequenceItem(
    tween: Tween(
      begin: HomeSizes.logoPopOvershoot,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeOut)),
    weight: 8,
  ),
]);

final Animatable<double> _sway = Tween(
  begin: (HomeSizes.logoTilt - HomeSizes.logoSway) / (2 * pi),
  end: (HomeSizes.logoTilt + HomeSizes.logoSway) / (2 * pi),
).chain(CurveTween(curve: Curves.easeInOut));

class HomeLogo extends StatefulWidget {
  const HomeLogo({super.key});

  @override
  State<HomeLogo> createState() => _HomeLogoState();
}

class _HomeLogoState extends State<HomeLogo> with TickerProviderStateMixin {
  late final AnimationController _popIn = AnimationController(
    vsync: this,
    duration: HomeSizes.logoPopDuration,
  );
  late final AnimationController _tilt = AnimationController(
    vsync: this,
    duration: HomeSizes.logoSwayHalf,
    // Starts upright, at the resting tilt.
    value: 0.5,
  );

  @override
  void initState() {
    super.initState();
    _popIn.forward().then((_) {
      if (mounted) _tilt.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _popIn.dispose();
    _tilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Semantics(
      label: text.appTitle,
      child: ExcludeSemantics(
        child: RotationTransition(
          turns: _sway.animate(_tilt),
          child: ScaleTransition(
            scale: _pop.animate(_popIn),
            child: Center(
              child: SizedBox(
                width: HomeSizes.logoWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LogoLine(text.logoBowl, AppColors.yellow),
                    _LogoLine(
                      text.logoKing,
                      AppColors.lighten(
                        AppColors.coral,
                        HomeSizes.selectedLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoLine extends StatelessWidget {
  const _LogoLine(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => OutlinedText(
    text,
    style: AppTextStyles.hero.copyWith(height: HomeSizes.logoLineHeight),
    color: color,
    outlineColor: AppColors.ink,
    outlineWidth: AppSizes.heroOutline,
    shadowColor: AppColors.ink,
    shadowOffset: AppSizes.textShadow,
  );
}
