import 'package:flutter/painting.dart';

abstract final class HomeSizes {
  static const double pagePadding = 16;
  static const double gap = 8;
  static const double sectionGap = 12;
  // Below the safe area of current iPhones; shorter screens scale Home down.
  static const double minHeight = 700;
  static const double tapTarget = 48;
  static const double radius = 16;
  static const double cardRadius = 24;
  static const double border = 3;
  static const double cardBorder = 6;
  static const double shadow = 4;
  static const double cardShadow = 6;
  static const double stripeWidth = 12;
  static const double controlHeight = 48;
  static const double buttonHeight = 62;
  static const double toggleWidth = 62;
  static const double toggleHeight = 36;
  static const double toggleThumb = 26;
  static const double toggleInset = 2;
  static const double highlightHeight = 0.38;
  static const double highlightOpacity = 0.7;
  static const double outlineWidth = 1;
  static const double selectedLight = 0.3;
  static const double unselectedLight = 0.8;
  static const double borderShade = 0.25;
  static const double shadowShade = 0.35;
  static const double cardShadowOpacity = 0.25;
  static const double logoTop = 0.105;
  static const double logoHeight = 0.20;
  static const double logoWidth = 240;
  static const double logoLineHeight = 0.9;
  static const double logoTilt = -0.035;
  static const double logoPopOvershoot = 1.18;
  static const Duration logoPopDuration = Duration(milliseconds: 600);
  // In radians, about 3 degrees each side of the resting tilt.
  static const double logoSway = 0.052;
  // Half a sway: one side to the other.
  static const Duration logoSwayHalf = Duration(milliseconds: 1_600);
  static const double laneTop = 0.31;
  static const double laneHeight = 0.43;
  static const double laneWidth = 1.3;
  static const double pinScale = 0.55;
  static const double pinSpread = 0.7;
  static const double guideStart = 0.12;
  static const double guideEnd = 0.68;
  static const double guideStep = 0.025;
  static const double guideRadius = 0.004;
  static const int framesPerNarrowRow = 5;
  static const int framesPerWideRow = 10;
  static const double cloudWidth = 100;
  static const double cloudHeight = 36;
  static const double cloudTravel = 740;
  static const double cloudStart = -180;
  static const double cloudReferenceWidth = 400;
  static const double cloudOpacity = 0.85;
  static const double cloudSideScale = 0.7;
  static const double cloudRight = 0.65;
  static const double cloudTop = -0.25;
  static const double hillTop = 0.57;
  static const double hillShoulder = 0.48;
  static const double hillDip = 0.67;
  static const double hillCenter = 0.5;
  static const double hillShade = 0.1;
  static const Offset controlPadding = Offset(8, 4);
  static const List<double> cloudTops = [0.09, 0.17, 0.22, 0.32, 0.4, 0.5];
  static const List<int> cloudDurations = [
    38_000,
    52_000,
    44_000,
    60_000,
    48_000,
    66_000,
  ];
  static const List<int> cloudOffsets = [
    6_000,
    30_000,
    20_000,
    44_000,
    12_000,
    52_000,
  ];
  // Common multiple of the six drift periods keeps the loop continuous.
  static const Duration cloudCycle = Duration(milliseconds: 652_080_000);
  static const Duration pressDuration = Duration(milliseconds: 80);
  // Half of the Start button pulse: grow, then shrink back the same time.
  static const Duration pulseHalf = Duration(milliseconds: 800);
  static const double pulseGrowth = 0.04;
  static const Duration chipPopDuration = Duration(milliseconds: 200);
  static const double chipPopGrowth = 0.1;
  static const Duration toggleDuration = Duration(milliseconds: 160);
}
