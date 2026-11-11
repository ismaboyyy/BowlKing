import 'package:flutter/painting.dart';

const String _luckiestGuy = 'LuckiestGuy';
const String _fredoka = 'Fredoka';

abstract final class AppTextStyles {
  static const TextStyle scoreXL = TextStyle(
    fontFamily: _luckiestGuy,
    fontSize: 96,
  );
  static const TextStyle hero = TextStyle(
    fontFamily: _luckiestGuy,
    fontSize: 72,
  );
  static const TextStyle title = TextStyle(
    fontFamily: _luckiestGuy,
    fontSize: 40,
  );
  static const TextStyle dialogTitle = TextStyle(
    fontFamily: _luckiestGuy,
    fontSize: 24,
  );
  static const TextStyle button = TextStyle(
    fontFamily: _luckiestGuy,
    fontSize: 26,
  );
  static const TextStyle heading = TextStyle(
    fontFamily: _luckiestGuy,
    fontSize: 20,
  );
  static const TextStyle body = TextStyle(
    fontFamily: _fredoka,
    fontWeight: FontWeight.w700,
    fontSize: 20,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: _fredoka,
    fontWeight: FontWeight.w700,
    fontSize: 14,
  );
}
