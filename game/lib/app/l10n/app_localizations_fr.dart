// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String highScore(int score) {
    return 'Record : $score';
  }

  @override
  String get languageEnglish => 'EN';

  @override
  String get languageFrench => 'FR';

  @override
  String get selectEnglish => 'Anglais';

  @override
  String get selectFrench => 'Français';

  @override
  String get logoBowl => 'BOWL';

  @override
  String get logoKing => 'KING';

  @override
  String get laneGuides => 'Guides de piste';

  @override
  String get pins => 'Quilles';

  @override
  String get frames => 'Frames';

  @override
  String get startGame => 'Jouer';

  @override
  String pinOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quilles',
      one: '1 quille',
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

  @override
  String get noGyroscopeTitle => 'Aucun gyroscope trouvé...';

  @override
  String get noGyroscopeMessage =>
      'Ce jeu détecte ton lancer avec le gyroscope du téléphone. Cet appareil n\'en détecte aucun, donc le jeu ne peut pas être joué ici...';
}
