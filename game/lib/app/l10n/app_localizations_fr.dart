// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'BowlKing';

  @override
  String get noGyroscopeTitle => 'Aucun gyroscope trouvé...';

  @override
  String get noGyroscopeMessage =>
      'Ce jeu détecte ton lancer avec le gyroscope du téléphone. Cet appareil n\'en détecte aucun, donc le jeu ne peut pas être joué ici...';
}
