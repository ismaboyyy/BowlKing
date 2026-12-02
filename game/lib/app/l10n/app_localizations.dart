import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @highScore.
  ///
  /// In en, this message translates to:
  /// **'High score : {score}'**
  String highScore(int score);

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'FR'**
  String get languageFrench;

  /// No description provided for @selectEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get selectEnglish;

  /// No description provided for @selectFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get selectFrench;

  /// No description provided for @logoBowl.
  ///
  /// In en, this message translates to:
  /// **'BOWL'**
  String get logoBowl;

  /// No description provided for @logoKing.
  ///
  /// In en, this message translates to:
  /// **'KING'**
  String get logoKing;

  /// No description provided for @bumpers.
  ///
  /// In en, this message translates to:
  /// **'Bumpers'**
  String get bumpers;

  /// No description provided for @aimCenter.
  ///
  /// In en, this message translates to:
  /// **'Initial direction: center of the lane'**
  String get aimCenter;

  /// No description provided for @aimLeft.
  ///
  /// In en, this message translates to:
  /// **'Aim {degrees} degrees left'**
  String aimLeft(int degrees);

  /// No description provided for @aimRight.
  ///
  /// In en, this message translates to:
  /// **'Aim {degrees} degrees right'**
  String aimRight(int degrees);

  /// No description provided for @pins.
  ///
  /// In en, this message translates to:
  /// **'Pins'**
  String get pins;

  /// No description provided for @frames.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get frames;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @pinOption.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pin} other{{count} pins}}'**
  String pinOption(int count);

  /// No description provided for @frameOption.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 frame} other{{count} frames}}'**
  String frameOption(int count);

  /// No description provided for @optionNumber.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String optionNumber(int count);

  /// No description provided for @frameBall.
  ///
  /// In en, this message translates to:
  /// **'Frame {frame} : Ball {ball}'**
  String frameBall(int frame, int ball);

  /// No description provided for @ballWeight.
  ///
  /// In en, this message translates to:
  /// **'Ball weight'**
  String get ballWeight;

  /// No description provided for @ballLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get ballLight;

  /// No description provided for @ballMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get ballMedium;

  /// No description provided for @ballHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get ballHeavy;

  /// No description provided for @throwBall.
  ///
  /// In en, this message translates to:
  /// **'Throw!'**
  String get throwBall;

  /// No description provided for @ballLightInfo.
  ///
  /// In en, this message translates to:
  /// **'Hits fewer pins, easy to swing.'**
  String get ballLightInfo;

  /// No description provided for @ballMediumInfo.
  ///
  /// In en, this message translates to:
  /// **'Hits more pins, needs a good swing.'**
  String get ballMediumInfo;

  /// No description provided for @ballHeavyInfo.
  ///
  /// In en, this message translates to:
  /// **'Can hit the most pins, needs a strong swing.'**
  String get ballHeavyInfo;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @newHighScore.
  ///
  /// In en, this message translates to:
  /// **'New high score!'**
  String get newHighScore;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @quitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit this game?'**
  String get quitTitle;

  /// No description provided for @quitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your score will be lost.'**
  String get quitMessage;

  /// No description provided for @keepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlaying;

  /// No description provided for @swingGrip.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone comfortably and keep it still to set your starting aim.'**
  String get swingGrip;

  /// No description provided for @aimCalibrating.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone still'**
  String get aimCalibrating;

  /// No description provided for @aimCalibrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibrating'**
  String get aimCalibrationTitle;

  /// No description provided for @aimReady.
  ///
  /// In en, this message translates to:
  /// **'Aim at the lane'**
  String get aimReady;

  /// No description provided for @aimInstructions.
  ///
  /// In en, this message translates to:
  /// **'Turn your phone to point the arrow.'**
  String get aimInstructions;

  /// No description provided for @confirmAim.
  ///
  /// In en, this message translates to:
  /// **'Lock aim'**
  String get confirmAim;

  /// No description provided for @aimLocked.
  ///
  /// In en, this message translates to:
  /// **'Swing now!'**
  String get aimLocked;

  /// No description provided for @throwPower.
  ///
  /// In en, this message translates to:
  /// **'Throw strength'**
  String get throwPower;

  /// No description provided for @swingMessage.
  ///
  /// In en, this message translates to:
  /// **'Swing your arm back, then forward. Keep a firm grip on your phone.'**
  String get swingMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @notDetectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Throw not detected. Try again!'**
  String get notDetectedTitle;

  /// No description provided for @notDetectedTipSwing.
  ///
  /// In en, this message translates to:
  /// **'Swing back, then forward, like a real throw'**
  String get notDetectedTipSwing;

  /// No description provided for @notDetectedTipStrong.
  ///
  /// In en, this message translates to:
  /// **'Make it one quick, strong swing'**
  String get notDetectedTipStrong;

  /// No description provided for @notDetectedTipTiming.
  ///
  /// In en, this message translates to:
  /// **'Keep your phone still at first, then look at it as you lock your aim'**
  String get notDetectedTipTiming;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @nextBall.
  ///
  /// In en, this message translates to:
  /// **'Next ball'**
  String get nextBall;

  /// No description provided for @nextFrame.
  ///
  /// In en, this message translates to:
  /// **'Next frame'**
  String get nextFrame;

  /// No description provided for @finalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get finalScore;

  /// No description provided for @strike.
  ///
  /// In en, this message translates to:
  /// **'STRIKE!'**
  String get strike;

  /// No description provided for @spare.
  ///
  /// In en, this message translates to:
  /// **'SPARE!'**
  String get spare;

  /// No description provided for @gutter.
  ///
  /// In en, this message translates to:
  /// **'GUTTER!'**
  String get gutter;

  /// No description provided for @miss.
  ///
  /// In en, this message translates to:
  /// **'MISS!'**
  String get miss;

  /// App name. Android shows it in the recent apps screen. The home screen name is set in Info.plist and AndroidManifest.xml.
  ///
  /// In en, this message translates to:
  /// **'BowlKing'**
  String get appTitle;

  /// Title of the No motion sensor screen, when only the gyroscope is missing.
  ///
  /// In en, this message translates to:
  /// **'No gyroscope found...'**
  String get missingGyroscopeTitle;

  /// Explanation in the card of the No motion sensor screen, when only the gyroscope is missing.
  ///
  /// In en, this message translates to:
  /// **'This game detects your throw with the phone\'s gyroscope and accelerometer. This device doesn\'t detect a gyroscope, so the game can\'t be played here...'**
  String get missingGyroscopeMessage;

  /// Title of the No motion sensor screen, when only the accelerometer is missing.
  ///
  /// In en, this message translates to:
  /// **'No accelerometer found...'**
  String get missingAccelerometerTitle;

  /// Explanation in the card of the No motion sensor screen, when only the accelerometer is missing.
  ///
  /// In en, this message translates to:
  /// **'This game detects your throw with the phone\'s gyroscope and accelerometer. This device doesn\'t detect an accelerometer, so the game can\'t be played here...'**
  String get missingAccelerometerMessage;

  /// Title of the No motion sensor screen, when both the gyroscope and the accelerometer are missing.
  ///
  /// In en, this message translates to:
  /// **'No motion sensors found...'**
  String get missingSensorsTitle;

  /// Explanation in the card of the No motion sensor screen, when both sensors are missing.
  ///
  /// In en, this message translates to:
  /// **'This game detects your throw with the phone\'s gyroscope and accelerometer. This device detects neither, so the game can\'t be played here...'**
  String get missingSensorsMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
