import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../duel/application/duel_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import 'sprint_controller.dart';

/// Estadísticas de una sesión de práctica (Sprint o Duelo), ya resueltas del
/// controller del modo correspondiente.
class PracticeResultView {
  const PracticeResultView({
    required this.isDuel,
    required this.score,
    required this.wpm,
    required this.accuracy,
  });

  final bool isDuel;
  final int score;
  final double wpm;
  final double accuracy;
}

/// Se construye **encima** de `sprintControllerProvider`/`duelControllerProvider`
/// (nunca los reemplaza): `practice_result_screen_test.dart` hace override
/// directo de `sprintControllerProvider`, y solo sigue aplicando si este
/// provider los lee en vez de sustituirlos.
final practiceResultProvider = Provider.family<PracticeResultView, GameMode>((ref, mode) {
  if (mode == GameMode.duel) {
    final game = ref.watch(duelControllerProvider);
    return PracticeResultView(
      isDuel: true,
      score: game.score,
      wpm: game.wpm,
      accuracy: game.accuracy,
    );
  }
  final game = ref.watch(sprintControllerProvider);
  return PracticeResultView(
    isDuel: false,
    score: game.currentWordIndex,
    wpm: game.wpm,
    accuracy: game.accuracy,
  );
});
