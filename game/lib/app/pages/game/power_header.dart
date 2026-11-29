import 'package:flutter/widgets.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/info_chip.dart';
import 'package:game/app/widgets/power_bar.dart';

/// The frame and ball chip with the power bar filling the rest of the row.
class PowerHeader extends StatelessWidget {
  const PowerHeader({
    super.key,
    required this.label,
    required this.power,
    this.fillsFromEmpty = false,
  });

  /// What the chip says.
  final String label;
  final double power;

  /// Whether the bar fills up from empty when it shows.
  final bool fillsFromEmpty;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Row(
      spacing: HomeSizes.sectionGap,
      children: [
        // The chip keeps room for the bar, so a long label is squeezed
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth:
                box.maxWidth -
                GameSizes.powerBarMinWidth -
                HomeSizes.sectionGap,
          ),
          child: InfoChip(label: label),
        ),
        Expanded(
          child: PowerBar(
            power: power,
            axis: Axis.horizontal,
            fillsFromEmpty: fillsFromEmpty,
          ),
        ),
      ],
    ),
  );
}
