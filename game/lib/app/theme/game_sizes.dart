import 'package:game/app/theme/home_sizes.dart';

abstract final class GameSizes {
  /// Fraction of the screen height.
  static const double laneBottom = 0.77;
  static const double laneWidth = 1.05;
  static const double laneGap = 20;
  static const double scorecardPadding = 6;
  static const double cellWidth = 29;
  // Room for the bonus ball marks of the last frame.
  static const double lastCellWidth = 38;
  static const double cellHeight = 36;
  static const double headerHeight =
      HomeSizes.pagePadding +
      HomeSizes.controlHeight +
      HomeSizes.sectionGap +
      2 * (HomeSizes.cardBorder + scorecardPadding) +
      cellHeight;
  static const double cellGap = 3;
  static const double cellRadius = 8;
  static const double paleCell = 0.6;
  static const double frameNumberOpacity = 0.4;
  static const double ballDot = 18;
  static const double weightInfoSize = 16;
  static const double dimOpacity = 0.6;
}
