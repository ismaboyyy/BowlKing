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
  String get bumpers => 'BARRIÈRES';

  @override
  String get aimCenter => 'Direction de départ : centre de la piste';

  @override
  String aimLeft(int degrees) {
    return 'Visée à $degrees degrés à gauche';
  }

  @override
  String aimRight(int degrees) {
    return 'Visée à $degrees degrés à droite';
  }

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
  String frameBall(int frame, int ball) {
    return 'Frame $frame : Lancer $ball';
  }

  @override
  String get ballWeight => 'Poids de la boule';

  @override
  String get ballLight => 'Légère';

  @override
  String get ballMedium => 'Moyenne';

  @override
  String get ballHeavy => 'Lourde';

  @override
  String get throwBall => 'Lance !';

  @override
  String get ballLightInfo => 'Fait tomber moins de quilles, facile à lancer.';

  @override
  String get ballMediumInfo =>
      'Fait tomber plus de quilles, demande un bon élan.';

  @override
  String get ballHeavyInfo =>
      'Peut faire tomber le plus de quilles, demande un élan fort.';

  @override
  String get home => 'Accueil';

  @override
  String get newHighScore => 'Nouveau record !';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get quitTitle => 'Quitter la partie ?';

  @override
  String get quitMessage => 'Ton score sera perdu.';

  @override
  String get keepPlaying => 'Continuer';

  @override
  String get swingGrip =>
      'Tiens le téléphone confortablement et garde-le immobile pour définir ta visée de départ.';

  @override
  String get aimCalibrating => 'Garde le téléphone immobile';

  @override
  String get aimCalibrationTitle => 'Étalonnage';

  @override
  String get aimReady => 'Vise la piste';

  @override
  String get aimInstructions => 'Tourne ton téléphone pour orienter la flèche.';

  @override
  String get confirmAim => 'Confirmer la visée';

  @override
  String get aimLocked => 'Lance !';

  @override
  String get throwPower => 'Force du lancer';

  @override
  String get swingMessage =>
      'Balance ton bras en arrière, puis en avant. Garde le téléphone bien en main.';

  @override
  String get cancel => 'Annuler';

  @override
  String get notDetectedTitle => 'Lancer non détecté. Réessaie !';

  @override
  String get notDetectedTipSwing =>
      'Balance le bras en arrière puis en avant, comme un vrai lancer';

  @override
  String get notDetectedTipStrong => 'Fais un seul geste rapide et fort';

  @override
  String get notDetectedTipTiming =>
      'Garde le téléphone immobile au départ, puis regarde-le en confirmant ta visée';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get nextBall => 'Lancer suivant';

  @override
  String get nextFrame => 'Frame suivante';

  @override
  String get finalScore => 'Score final';

  @override
  String get strike => 'STRIKE !';

  @override
  String get spare => 'SPARE !';

  @override
  String get gutter => 'GOUTTIÈRE !';

  @override
  String get miss => 'RATÉ !';

  @override
  String get appTitle => 'BowlKing';

  @override
  String get missingGyroscopeTitle => 'Aucun gyroscope trouvé...';

  @override
  String get missingGyroscopeMessage =>
      'Ce jeu détecte ton lancer avec le gyroscope et l\'accéléromètre du téléphone. Cet appareil ne détecte aucun gyroscope, donc le jeu ne peut pas être joué ici...';

  @override
  String get missingAccelerometerTitle => 'Aucun accéléromètre trouvé...';

  @override
  String get missingAccelerometerMessage =>
      'Ce jeu détecte ton lancer avec le gyroscope et l\'accéléromètre du téléphone. Cet appareil ne détecte aucun accéléromètre, donc le jeu ne peut pas être joué ici...';

  @override
  String get missingSensorsTitle => 'Aucun capteur de mouvement trouvé...';

  @override
  String get missingSensorsMessage =>
      'Ce jeu détecte ton lancer avec le gyroscope et l\'accéléromètre du téléphone. Cet appareil ne détecte ni l\'un ni l\'autre, donc le jeu ne peut pas être joué ici...';
}
