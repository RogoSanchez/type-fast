import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';

/// Categorías por defecto del modo basta (fallback de la práctica local y de
/// salas sin categorías configuradas).
///
/// Son datos de la ronda (igual que las categorías del diccionario), no se
/// traducen por pantalla.
const List<String> kDefaultBastaCategories = [
  'Animal',
  'País o ciudad',
  'Comida',
  'Nombre',
];

/// Construye un match de práctica local del modo basta (matchId vacío → sin
/// escrituras de red, mismo contrato anti-fuga que sprint/duel).
///
/// Lo usan [BastaScreen] (arranque de práctica) y el "Jugar de nuevo" de la
/// pantalla de resultados.
BastaMatch buildPracticeBastaMatch({
  required int durationSeconds,
  List<String>? categories,
}) =>
    Match.basta(
      matchId: '',
      mode: GameMode.basta,
      status: 'playing',
      durationSeconds: durationSeconds,
      categories: categories ?? kDefaultBastaCategories,
      // La práctica es UNA sola ronda (totalRounds = 1 = currentRound).
      totalRounds: 1,
      currentRound: 1,
      roundPhase: 'letter',
      scores: const {},
    ) as BastaMatch;