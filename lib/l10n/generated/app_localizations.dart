import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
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
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// App title
  ///
  /// In en, this message translates to:
  /// **'Cosmic Rush'**
  String get appTitle;

  /// Prompt to start the game
  ///
  /// In en, this message translates to:
  /// **'TAP TO START'**
  String get tapToStart;

  /// Prompt to play again after game over
  ///
  /// In en, this message translates to:
  /// **'TAP TO PLAY AGAIN'**
  String get tapToPlayAgain;

  /// Score label
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get score;

  /// Distance label
  ///
  /// In en, this message translates to:
  /// **'DIST'**
  String get distance;

  /// Distance value with unit
  ///
  /// In en, this message translates to:
  /// **'{meters}m'**
  String distanceValue(int meters);

  /// Multiplier label
  ///
  /// In en, this message translates to:
  /// **'MULTI'**
  String get multiplier;

  /// Multiplier value
  ///
  /// In en, this message translates to:
  /// **'x{value}'**
  String multiplierValue(String value);

  /// Combo counter
  ///
  /// In en, this message translates to:
  /// **'COMBO {count}'**
  String combo(int count);

  /// Game over title
  ///
  /// In en, this message translates to:
  /// **'RUN COMPLETE'**
  String get runComplete;

  /// Best combo stat
  ///
  /// In en, this message translates to:
  /// **'BEST COMBO  {count}'**
  String bestCombo(int count);

  /// Distance stat on game over screen
  ///
  /// In en, this message translates to:
  /// **'DISTANCE  {meters}m'**
  String distanceStat(int meters);

  /// 1 minute game mode
  ///
  /// In en, this message translates to:
  /// **'1 MIN'**
  String get modeOneMinute;

  /// 3 minutes game mode
  ///
  /// In en, this message translates to:
  /// **'3 MIN'**
  String get modeThreeMinutes;

  /// Infinite game mode
  ///
  /// In en, this message translates to:
  /// **'∞'**
  String get modeInfinite;

  /// Leaderboard title
  ///
  /// In en, this message translates to:
  /// **'LEADERBOARD'**
  String get leaderboard;

  /// Daily leaderboard tab
  ///
  /// In en, this message translates to:
  /// **'DAILY'**
  String get daily;

  /// Weekly leaderboard tab
  ///
  /// In en, this message translates to:
  /// **'WEEKLY'**
  String get weekly;

  /// All time leaderboard tab
  ///
  /// In en, this message translates to:
  /// **'ALL TIME'**
  String get allTime;

  /// Rank label
  ///
  /// In en, this message translates to:
  /// **'RANK'**
  String get rank;

  /// Notification when player overtakes a ghost
  ///
  /// In en, this message translates to:
  /// **'GHOST PASSED!'**
  String get ghostOvertaken;

  /// Notification when close to top 10
  ///
  /// In en, this message translates to:
  /// **'ALMOST TOP 10!'**
  String get almostTopTen;

  /// Notification when passing another player
  ///
  /// In en, this message translates to:
  /// **'YOU PASSED {name}!'**
  String youPassed(String name);

  /// Rewarded ad: multiply score
  ///
  /// In en, this message translates to:
  /// **'MULTIPLY SCORE x2'**
  String get adsMultiplyScore;

  /// Rewarded ad: recover combo
  ///
  /// In en, this message translates to:
  /// **'RECOVER COMBO'**
  String get adsRecoverCombo;

  /// Rewarded ad: initial boost
  ///
  /// In en, this message translates to:
  /// **'INITIAL BOOST'**
  String get adsInitialBoost;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retry;

  /// Settings title
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settings;

  /// Language setting
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get language;

  /// Sound setting
  ///
  /// In en, this message translates to:
  /// **'SOUND'**
  String get sound;

  /// New best score notification
  ///
  /// In en, this message translates to:
  /// **'NEW BEST!'**
  String get newBestScore;

  /// Loading indicator
  ///
  /// In en, this message translates to:
  /// **'LOADING...'**
  String get loading;

  /// No internet connection message
  ///
  /// In en, this message translates to:
  /// **'OFFLINE MODE'**
  String get noConnection;

  /// Watch a rewarded ad button
  ///
  /// In en, this message translates to:
  /// **'WATCH AD'**
  String get adsWatchAd;

  /// Ad loading state
  ///
  /// In en, this message translates to:
  /// **'LOADING AD...'**
  String get adsLoading;

  /// Ad not available message
  ///
  /// In en, this message translates to:
  /// **'AD NOT AVAILABLE'**
  String get adsNotAvailable;

  /// Score was doubled via ad
  ///
  /// In en, this message translates to:
  /// **'SCORE DOUBLED!'**
  String get adsScoreDoubled;

  /// Combo was recovered via ad
  ///
  /// In en, this message translates to:
  /// **'COMBO RECOVERED!'**
  String get adsComboRecovered;

  /// Initial boost applied via ad
  ///
  /// In en, this message translates to:
  /// **'BOOSTED!'**
  String get adsBoosted;

  /// Conjunction between score and ad options
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get adsOr;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return SEn();
    case 'es': return SEs();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
