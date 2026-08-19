import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/l10n/app_localizations.dart';

/// Categorías por defecto del modo basta localizadas según el idioma activo
/// (fallback de la práctica local y de salas sin categorías configuradas).
List<String> defaultBastaCategories(AppLocalizations l10n) => [
      l10n.bastaDefaultCategoryAnimal,
      l10n.bastaDefaultCategoryCityOrCountry,
      l10n.bastaDefaultCategoryFood,
      l10n.bastaDefaultCategoryName,
    ];

/// Categorías por defecto en español (fallback sin contexto, p. ej. al crear
/// una sala desde un servicio que no conoce el idioma activo).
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
      categories: (categories != null && categories.isNotEmpty)
          ? categories
          : kDefaultBastaCategories,
      // La práctica es UNA sola ronda (totalRounds = 1 = currentRound).
      totalRounds: 1,
      currentRound: 1,
      roundPhase: 'letter',
      scores: const {},
    ) as BastaMatch;