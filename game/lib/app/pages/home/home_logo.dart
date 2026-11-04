import 'package:flutter/widgets.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/outlined_text.dart';

class HomeLogo extends StatelessWidget {
  const HomeLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Semantics(
      label: text.appTitle,
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: HomeSizes.logoTilt,
          child: Center(
            child: SizedBox(
              width: HomeSizes.logoWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LogoLine(text.logoBowl, AppColors.yellow),
                  _LogoLine(
                    text.logoKing,
                    AppColors.lighten(AppColors.coral, HomeSizes.selectedLight),
                  ),
                ],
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
