import 'dart:ui';

import 'package:game/app/theme/app_colors.dart';
import 'package:game/domain/entities/ball_weight.dart';

extension BallStyle on BallWeight {
  Color get color => switch (this) {
    BallWeight.light => AppColors.ballLight,
    BallWeight.medium => AppColors.ballMedium,
    BallWeight.heavy => AppColors.ballHeavy,
  };

  double get size => switch (this) {
    BallWeight.light => 0.88,
    BallWeight.medium => 1,
    BallWeight.heavy => 1.12,
  };
}
