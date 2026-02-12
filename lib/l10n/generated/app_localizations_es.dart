// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class SEs extends S {
  SEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Cosmic Rush';

  @override
  String get tapToStart => 'TOCA PARA INICIAR';

  @override
  String get tapToPlayAgain => 'TOCA PARA JUGAR DE NUEVO';

  @override
  String get score => 'PUNTOS';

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
  String get runComplete => 'CARRERA COMPLETA';

  @override
  String bestCombo(int count) {
    return 'MEJOR COMBO  $count';
  }

  @override
  String distanceStat(int meters) {
    return 'DISTANCIA  ${meters}m';
  }

  @override
  String get modeOneMinute => '1 MIN';

  @override
  String get modeThreeMinutes => '3 MIN';

  @override
  String get modeInfinite => '∞';

  @override
  String get leaderboard => 'CLASIFICACIÓN';

  @override
  String get daily => 'DIARIO';

  @override
  String get weekly => 'SEMANAL';

  @override
  String get allTime => 'HISTÓRICO';

  @override
  String get rank => 'POSICIÓN';

  @override
  String get ghostOvertaken => '¡FANTASMA SUPERADO!';

  @override
  String get almostTopTen => '¡CASI EN EL TOP 10!';

  @override
  String youPassed(String name) {
    return '¡SUPERASTE A $name!';
  }

  @override
  String get adsMultiplyScore => 'MULTIPLICAR PUNTOS x2';

  @override
  String get adsRecoverCombo => 'RECUPERAR COMBO';

  @override
  String get adsInitialBoost => 'IMPULSO INICIAL';

  @override
  String get retry => 'REINTENTAR';

  @override
  String get settings => 'AJUSTES';

  @override
  String get language => 'IDIOMA';

  @override
  String get sound => 'SONIDO';

  @override
  String get newBestScore => '¡NUEVO RÉCORD!';

  @override
  String get loading => 'CARGANDO...';

  @override
  String get noConnection => 'MODO SIN CONEXIÓN';

  @override
  String get adsWatchAd => 'VER ANUNCIO';

  @override
  String get adsLoading => 'CARGANDO ANUNCIO...';

  @override
  String get adsNotAvailable => 'ANUNCIO NO DISPONIBLE';

  @override
  String get adsScoreDoubled => '¡PUNTOS DUPLICADOS!';

  @override
  String get adsComboRecovered => '¡COMBO RECUPERADO!';

  @override
  String get adsBoosted => '¡IMPULSO ACTIVADO!';

  @override
  String get adsOr => 'o';
}
