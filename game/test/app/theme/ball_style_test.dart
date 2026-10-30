import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/ball_style.dart';
import 'package:game/domain/entities/ball_weight.dart';

void main() {
  group('BallStyle', () {
    test('gives each weight its own color', () {
      expect(BallWeight.light.color, AppColors.ballLight);
      expect(BallWeight.medium.color, AppColors.coral);
      expect(BallWeight.heavy.color, AppColors.ballHeavy);
    });

    test('makes a heavier ball bigger', () {
      expect(BallWeight.light.size, lessThan(BallWeight.medium.size));
      expect(BallWeight.medium.size, 1);
      expect(BallWeight.heavy.size, greaterThan(BallWeight.medium.size));
    });

    test('derives the light and heavy shades from coral', () {
      expect(
        AppColors.ballLight,
        isSameColorAs(AppColors.lighten(AppColors.coral, 0.2)),
      );
      expect(
        AppColors.ballHeavy,
        isSameColorAs(AppColors.darken(AppColors.coral, 0.25)),
      );
    });
  });
}
