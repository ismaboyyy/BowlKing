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
  String get laneGuides => 'Lane guides';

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
  String get appTitle => 'BowlKing';
}
