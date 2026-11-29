import 'package:game/app/theme/home_sizes.dart';
import 'package:flutter/painting.dart';

abstract final class GameSizes {
  static const double laneGap = 20;
  static const Size liveAimSize = Size(54, 78);
  static const double powerBarLength = 160;
  static const double powerBarThickness = 22;
  static const double powerBarBorder = 2;
  static const double powerBarLabelGap = 4;
  static const double powerBarMinWidth = 96;
  static const double powerBarTrackOpacity = 0.35;
  static const double liveAimNeck = 0.48;
  static const double liveAimTail = 0.12;
  static const double liveAimOutline = 3;
  static const double aimPendingOpacity = 0.4;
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
  static const double frameNumberDrop = 2;
  static const double ballDot = 18;
  static const double weightInfoSize = 16;
  static const double dimOpacity = 0.6;
  static const double tipBadge = 34;

  /// The digits of the title font sit high, this brings them to the middle.
  static const double tipDigitDrop = 4;
  static const double tipRowGap = 12;
  static const double tipDash = 6;
  static const double tipDashStroke = 1.5;
}
