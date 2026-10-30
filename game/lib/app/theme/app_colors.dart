import 'package:flutter/painting.dart';

abstract final class AppColors {
  static const Color teal700 = Color(0xFF227C9D);
  static const Color teal500 = Color(0xFF17C3B2);
  static const Color yellow = Color(0xFFFCFDAF);
  static const Color coral = Color(0xFFFE6D73);
  static const Color lilac = Color(0xFFEDC9FF);
  static const Color ink = Color(0xFF164F66);
  static const Color panelFill = Color(0xFFF5E3FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  static const Color ballLight = Color(0xFFFE8A8F);
  static const Color ballMedium = coral;
  static const Color ballHeavy = Color(0xFFC46670);

  static Color darken(Color color, double amount) =>
      Color.lerp(color, ink, amount)!;

  static Color lighten(Color color, double amount) =>
      Color.lerp(color, white, amount)!;
}
