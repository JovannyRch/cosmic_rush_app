// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cosmic Rush';

  @override
  String get tapToStart => 'TAP TO START';

  @override
  String get tapToPlayAgain => 'TAP TO PLAY AGAIN';

  @override
  String get score => 'SCORE';

  @override
  String get distance => 'DIST';

  @override
  String distanceValue(int meters) {
    return '${meters}m';
  }

  @override
  String get multiplier => 'MULTI';

  @override
  String multiplierValue(String value) {
    return 'x$value';
  }

  @override
  String combo(int count) {
    return 'COMBO $count';
  }

  @override
  String get runComplete => 'RUN COMPLETE';

  @override
  String bestCombo(int count) {
    return 'BEST COMBO  $count';
  }

  @override
  String distanceStat(int meters) {
    return 'DISTANCE  ${meters}m';
  }

  @override
  String get modeOneMinute => '1 MIN';

  @override
  String get modeThreeMinutes => '3 MIN';

  @override
  String get modeInfinite => '∞';

  @override
  String get leaderboard => 'LEADERBOARD';

  @override
  String get daily => 'DAILY';

  @override
  String get weekly => 'WEEKLY';

  @override
  String get allTime => 'ALL TIME';

  @override
  String get rank => 'RANK';

  @override
  String get ghostOvertaken => 'GHOST PASSED!';

  @override
  String get almostTopTen => 'ALMOST TOP 10!';

  @override
  String youPassed(String name) {
    return 'YOU PASSED $name!';
  }

  @override
  String get adsMultiplyScore => 'MULTIPLY SCORE x2';

  @override
  String get adsRecoverCombo => 'RECOVER COMBO';

  @override
  String get adsInitialBoost => 'INITIAL BOOST';

  @override
  String get retry => 'RETRY';

  @override
  String get settings => 'SETTINGS';

  @override
  String get language => 'LANGUAGE';

  @override
  String get sound => 'SOUND';

  @override
  String get newBestScore => 'NEW BEST!';

  @override
  String get loading => 'LOADING...';

  @override
  String get noConnection => 'OFFLINE MODE';

  @override
  String get adsWatchAd => 'WATCH AD';

  @override
  String get adsLoading => 'LOADING AD...';

  @override
  String get adsNotAvailable => 'AD NOT AVAILABLE';

  @override
  String get adsScoreDoubled => 'SCORE DOUBLED!';

  @override
  String get adsComboRecovered => 'COMBO RECOVERED!';

  @override
  String get adsBoosted => 'BOOSTED!';

  @override
  String get adsOr => 'or';
}
