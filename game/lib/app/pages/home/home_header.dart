import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/cubits/locale_cubit.dart';
import 'package:game/app/cubits/locale_state.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/domain/entities/language.dart';
import 'package:game/domain/entities/sound.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.highScore});

  final int highScore;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: InfoChip(label: text.highScore(highScore))),
        const SizedBox(width: HomeSizes.sectionGap),
        // Language switch between English and French, saved for the next launch
        BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, state) => Row(
            children: [
              OptionChip(
                label: text.languageEnglish,
                selected: state.language == Language.en,
                semanticLabel: text.selectEnglish,
                onSelected: () => _select(context, Language.en),
              ),
              const SizedBox(width: HomeSizes.gap),
              OptionChip(
                label: text.languageFrench,
                selected: state.language == Language.fr,
                semanticLabel: text.selectFrench,
                onSelected: () => _select(context, Language.fr),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _select(BuildContext context, Language language) {
    context.read<AudioCubit>().play(Sound.chipSelect);
    context.read<LocaleCubit>().selectLocale(language);
  }
}
