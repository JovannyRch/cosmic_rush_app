import 'package:cosmic_rush/game/models/game_config.dart';

/// Resultado de la validación anti-cheat.
class ValidationResult {
  final bool isValid;
  final String? reason;

  const ValidationResult.valid() : isValid = true, reason = null;

  const ValidationResult.invalid(this.reason) : isValid = false;
}

/// Validador anti-cheat del lado del cliente.
///
/// También se ejecuta en Cloud Functions para doble verificación.
class AntiCheatValidator {
  const AntiCheatValidator._();

  /// Valida un run completo antes de enviarlo al servidor.
  static ValidationResult validate({
    required double score,
    required double distance,
    required int totalTaps,
    required int durationSeconds,
    required double maxVelocity,
    required int maxCombo,
    required String gameMode,
  }) {
    // 1. Duración real vs modo
    if (gameMode == 'oneMinute' && durationSeconds > 65) {
      return const ValidationResult.invalid('duration_exceeded');
    }
    if (gameMode == 'threeMinutes' && durationSeconds > 185) {
      return const ValidationResult.invalid('duration_exceeded');
    }

    // 2. Taps por segundo promedio
    if (durationSeconds > 0) {
      final avgTapsPerSecond = totalTaps / durationSeconds;
      if (avgTapsPerSecond > GameConfig.maxTapsPerSecond) {
        return const ValidationResult.invalid('taps_too_fast');
      }
    }

    // 3. Velocidad máxima posible
    // Con el impulso máximo y sin drag, la velocidad no puede superar:
    // maxTapsPerSecond * tapImpulse * maxMultiplier (un frame ideal)
    final theoreticalMaxVelocity = GameConfig.maxVelocity * 1.1;
    if (maxVelocity > theoreticalMaxVelocity) {
      return const ValidationResult.invalid('velocity_impossible');
    }

    // 4. Score máximo teórico
    // score = velocity * multiplier * dt, acumulado
    // Max teórico: maxVelocity * maxMultiplier * durationSeconds
    final theoreticalMaxScore =
        GameConfig.maxVelocity *
        GameConfig.maxMultiplier *
        durationSeconds *
        1.2;
    if (score > theoreticalMaxScore) {
      return const ValidationResult.invalid('score_impossible');
    }

    // 5. Combo imposible
    // Combo máximo = taps totales (cada tap puede ser +1)
    if (maxCombo > totalTaps) {
      return const ValidationResult.invalid('combo_impossible');
    }

    // 6. Score negativo o distancia negativa
    if (score < 0 || distance < 0) {
      return const ValidationResult.invalid('negative_values');
    }

    return const ValidationResult.valid();
  }
}
