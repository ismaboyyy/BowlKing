// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BowlKing';

  @override
  String get noGyroscopeTitle => 'No gyroscope found...';

  @override
  String get noGyroscopeMessage =>
      'This game detects your throw with the phone\'s gyroscope. This device doesn\'t detect one, so the game can\'t be played here...';
}
