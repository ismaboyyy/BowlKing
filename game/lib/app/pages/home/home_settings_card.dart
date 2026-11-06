import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/cubits/audio_cubit.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/candy_card.dart';
import 'package:game/app/widgets/lane_guides_toggle.dart';
import 'package:game/app/widgets/option_chip.dart';
import 'package:game/app/widgets/primary_button.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/pin_layout.dart';
import 'package:game/domain/entities/sound.dart';

class HomeSettingsCard extends StatelessWidget {
  const HomeSettingsCard({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cubit = context.read<HomeCubit>();
    final audio = context.read<AudioCubit>();
    return CandyCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Lane guides heading with its on and off switch
          Row(
            children: [
              Expanded(child: _Heading(text.laneGuides)),
              LaneGuidesToggle(
                value: state.settings.laneGuides,
                label: text.laneGuides,
                onChanged: () {
                  audio.play(Sound.buttonTap);
                  cubit.toggleLaneGuides();
                },
              ),
            ],
          ),
          const SizedBox(height: HomeSizes.sectionGap),
          // Choice of how many pins stand on the lane
          _Heading(text.pins),
          const SizedBox(height: HomeSizes.gap),
          _OptionGrid(
            counts: pinCounts,
            selected: state.settings.pinCount,
            label: text.pinOption,
            onSelected: (count) {
              audio.play(Sound.chipSelect);
              cubit.selectPins(count);
            },
          ),
          const SizedBox(height: HomeSizes.sectionGap),
          // Choice of how many frames the game lasts, on several rows if narrow
          _Heading(text.frames),
          const SizedBox(height: HomeSizes.gap),
          _OptionGrid(
            counts: List.generate(maxFrameCount, (i) => i + minFrameCount),
            selected: state.settings.frameCount,
            label: text.frameOption,
            onSelected: (count) {
              audio.play(Sound.chipSelect);
              cubit.selectFrames(count);
            },
            frames: true,
          ),
          const SizedBox(height: HomeSizes.sectionGap),
          // Button that starts the game, off while the high score loads
          PrimaryButton(
            label: text.startGame,
            onPressed: state.loading
                ? null
                : () {
                    audio.play(Sound.buttonTap);
                    cubit.startGame();
                  },
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.heading.copyWith(color: AppColors.ink));
}

class _OptionGrid extends StatelessWidget {
  const _OptionGrid({
    required this.counts,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.frames = false,
  });

  final List<int> counts;
  final int selected;
  final String Function(int) label;
  final ValueChanged<int> onSelected;
  final bool frames;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide =
          constraints.maxWidth >=
          HomeSizes.framesPerWideRow * HomeSizes.tapTarget +
              (HomeSizes.framesPerWideRow - 1) * HomeSizes.gap;
      final preferredColumns = frames
          ? (wide ? HomeSizes.framesPerWideRow : HomeSizes.framesPerNarrowRow)
          : counts.length;
      final availableColumns = max(
        1,
        ((constraints.maxWidth + HomeSizes.gap) /
                (HomeSizes.tapTarget + HomeSizes.gap))
            .floor(),
      );
      final columns = min(preferredColumns, availableColumns);
      final width =
          (constraints.maxWidth - (columns - 1) * HomeSizes.gap) / columns;
      return Wrap(
        spacing: HomeSizes.gap,
        runSpacing: HomeSizes.sectionGap,
        children: [
          for (final count in counts)
            SizedBox(
              width: width,
              child: OptionChip(
                key: ValueKey('${frames ? 'frames' : 'pins'}-$count'),
                label: AppLocalizations.of(context).optionNumber(count),
                semanticLabel: label(count),
                selected: count == selected,
                onSelected: () => onSelected(count),
              ),
            ),
        ],
      );
    },
  );
}
