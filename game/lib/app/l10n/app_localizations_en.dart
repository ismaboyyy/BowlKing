// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String highScore(int score) {
    return 'High score : $score';
  }

  @override
  String get languageEnglish => 'EN';

  @override
  String get languageFrench => 'FR';

  @override
  String get selectEnglish => 'English';

  @override
  String get selectFrench => 'French';

  @override
  String get logoBowl => 'BOWL';

  @override
  String get logoKing => 'KING';

  @override
  String get bumpers => 'Bumpers';

  @override
  String get aimCenter => 'Initial direction: center of the lane';

  @override
  String aimLeft(int degrees) {
    return 'Aim $degrees degrees left';
  }

  @override
  String aimRight(int degrees) {
    return 'Aim $degrees degrees right';
  }

  @override
  String get pins => 'Pins';

  @override
  String get frames => 'Frames';

  @override
  String get startGame => 'Start game';

  @override
  String pinOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pins',
      one: '1 pin',
    );
    return '$_temp0';
  }

  @override
  String frameOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames',
      one: '1 frame',
    );
    return '$_temp0';
  }

  @override
  String optionNumber(int count) {
    return '$count';
  }

  @override
  String frameBall(int frame, int ball) {
    return 'Frame $frame : Ball $ball';
  }

  @override
  String get ballWeight => 'Ball weight';

  @override
  String get ballLight => 'Light';

  @override
  String get ballMedium => 'Medium';

  @override
  String get ballHeavy => 'Heavy';

  @override
  String get throwBall => 'Throw!';

  @override
  String get ballLightInfo => 'Drifts more, knocks over fewer pins.';

  @override
  String get ballMediumInfo => 'A balance of control and power.';

  @override
  String get ballHeavyInfo => 'Drifts less, knocks over more pins.';

  @override
  String get home => 'Home';

  @override
  String get newHighScore => 'New high score!';

  @override
  String get playAgain => 'Play again';

  @override
  String get quitTitle => 'Quit this game?';

  @override
  String get quitMessage => 'Your score will be lost.';

  @override
  String get keepPlaying => 'Keep playing';

  @override
  String get swingGrip =>
      'Hold your phone comfortably and keep it still to set your starting aim.';

  @override
  String get aimCalibrating => 'Hold your phone still';

  @override
  String get aimReady => 'Aim, then swing!';

  @override
  String get swingMessage =>
      'The arrow follows your aim. Swing your arm back, then forward. Keep a firm grip on your phone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get notDetectedTitle => 'Throw not detected. Try again!';

  @override
  String get notDetectedTipSwing => 'Swing your arm like a real bowling throw';

  @override
  String get notDetectedTipStrong => 'Make it one quick, strong swing';

  @override
  String get notDetectedTipTiming =>
      'Keep your phone still at first and wait for the arrow to light up';

  @override
  String get tryAgain => 'Try again';

  @override
  String get nextBall => 'Next ball';

  @override
  String get nextFrame => 'Next frame';

  @override
  String get finalScore => 'Final score';

  @override
  String get strike => 'STRIKE!';

  @override
  String get spare => 'SPARE!';

  @override
  String get gutter => 'GUTTER!';

  @override
  String get appTitle => 'BowlKing';

  @override
  String get missingGyroscopeTitle => 'No gyroscope found...';

  @override
  String get missingGyroscopeMessage =>
      'This game detects your throw with the phone\'s gyroscope and accelerometer. This device doesn\'t detect a gyroscope, so the game can\'t be played here...';

  @override
  String get missingAccelerometerTitle => 'No accelerometer found...';

  @override
  String get missingAccelerometerMessage =>
      'This game detects your throw with the phone\'s gyroscope and accelerometer. This device doesn\'t detect an accelerometer, so the game can\'t be played here...';

  @override
  String get missingSensorsTitle => 'No motion sensors found...';

  @override
  String get missingSensorsMessage =>
      'This game detects your throw with the phone\'s gyroscope and accelerometer. This device detects neither, so the game can\'t be played here...';
}
