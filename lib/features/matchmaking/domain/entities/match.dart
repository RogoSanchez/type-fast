import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/translation_dictionary.dart';
import 'game_mode.dart';
import 'player_state.dart';
import 'translation_round.dart';

part 'match.freezed.dart';
part 'match.g.dart';

/// Una partida activa (nodo `activeMatches/{matchId}`).
///
/// Clase base sellada con ÚNICAMENTE los campos comunes a todos los modos.
/// Cada modo es una variante sellada con sus propios campos:
///
///  - [SprintMatch]: lista de palabras (`wordList`) y texto (`text`).
///  - [DuelMatch]: dirección del diccionario (`dictDirection`) y rondas de
///    traducción (`rounds`).
///  - [BastaMatch]: letra (`letter`), respuestas (`answers`), vetos
///    (`vetoes`), categorías (`categories`) y la máquina de rondas
///    compartida (`roundPhase`, `currentRound`, `totalRounds`, `scores`).
///
/// Firebase RTDB guarda el registro con el discriminador textual `mode`
/// ('sprint' | 'duel' | 'basta'); [Match.fromJson] lo despacha por ese campo
/// para reconstruir la variante correcta.
@freezed
sealed class Match with _$Match {
  const Match._();

  const factory Match.sprint({
    required String matchId,
    required GameMode mode,
    @Default('waiting') String status,
    @Default(0) int startTimestamp,
    @Default(60) int durationSeconds,
    @Default(<String, PlayerState>{}) Map<String, PlayerState> players,
    String? winnerId,
    /// Quién creó la partida (el host). Vive en el nodo; todos los clientes
    /// pueden saber quién es el host sin estado local.
    @Default('') String hostId,
    /// Marca de desconexión del host a mitad de partida (Camino A en el
    /// match): la guardia `onDisconnect` del host la escribe (timestamp de
    /// servidor) cuando su conexión cae. `null` = host conectado.
    int? hostDisconnectedAt,
    /// Palabras del modo sprint, compartidas por todos los jugadores (paridad).
    @Default(<String>[]) List<String> wordList,
    /// Texto del modo sprint (reservado; hoy siempre vacío).
    @Default('') String text,
  }) = SprintMatch;

  const factory Match.duel({
    required String matchId,
    required GameMode mode,
    @Default('waiting') String status,
    @Default(0) int startTimestamp,
    @Default(60) int durationSeconds,
    @Default(<String, PlayerState>{}) Map<String, PlayerState> players,
    String? winnerId,
    /// Quién creó la partida (el host).
    @Default('') String hostId,
    /// Marca de desconexión del host a mitad de partida (Camino A en el
    /// match); `null` = host conectado.
    int? hostDisconnectedAt,
    /// Dirección del diccionario del modo duelo (`es-en`/`en-es`).
    @Default('es-en') String dictDirection,
    /// Rondas de traducción del modo duelo, compartidas por ambos jugadores.
    @Default(<TranslationRound>[]) List<TranslationRound> rounds,
  }) = DuelMatch;

  const factory Match.basta({
    required String matchId,
    required GameMode mode,
    @Default('waiting') String status,
    @Default(0) int startTimestamp,
    @Default(60) int durationSeconds,
    @Default(<String, PlayerState>{}) Map<String, PlayerState> players,
    String? winnerId,
    /// Quién creó la partida (el host).
    @Default('') String hostId,
    /// Marca de desconexión del host a mitad de partida (Camino A en el
    /// match); `null` = host conectado.
    int? hostDisconnectedAt,
    /// Letra de la ronda actual de basta (mayúscula). Solo aplica al modo
    /// basta: la fija la ruleta vía `setBastaLetter`, así que arranca vacía.
    @Default('') String letter,
    /// Semilla de la ruleta de basta: la publica el host (vía
    /// `setBastaLetterSeed`) ANTES de fijar la letra para que TODOS los
    /// dispositivos reproduzcan la MISMA animación y aterricen en la misma
    /// letra (la letra es una función determinista de esta semilla). 0 = aún
    /// no se ha tirado.
    @Default(0) int letterSeed,
    /// Instante (tiempo de SERVIDOR, ms epoch) en el que TODOS los
    /// dispositivos deben arrancar la animación de la ruleta. Lo calcula el
    /// host (ahora_servidor + margen) al publicar la semilla; 0 = aún no se ha
    /// tirado. Así ambos dispositivos arrancan (y aterrizan) a la vez.
    @Default(0) int spinStartAt,
    /// Instante (tiempo de SERVIDOR, ms epoch) en el que TODOS los
    /// dispositivos deben arrancar el timer de la ronda tras fijar la letra.
    /// Lo calcula el host (`serverTime + kRoundStartDelay`) al persistir
    /// `letter` + `roundPhase='playing'`. 0 = aún no se ha fijado.
    @Default(0) int roundStartAt,
    /// Respuestas de basta: `answers[playerId][category] = palabra`.
    @Default(<String, Map<String, String>>{})
    Map<String, Map<String, String>> answers,
    /// Vetos de basta: `vetoes[ownerId][category][word][voterId] = true`
    /// (los usuarios pueden vetar cuantas palabras quieran; el voter entiende
    /// por cada palabra impugnada de cada dueño/categoría).
    @Default(<String, Map<String, Map<String, Map<String, bool>>>>{})
    Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes,
    /// Categorías de la ronda, heredadas de la sala al crear el match.
    @Default(<String>[]) List<String> categories,
    /// Fase COMPARTIDA de la ronda actual en el nodo (reloj único):
    /// 'letter' | 'playing' | 'correcting'. El paso a la vista de podio NO
    /// depende del nodo: cada jugador avanza solo al terminar su corrección
    /// ([corrected]). El nodo solo vuelve a 'letter' cuando el host arranca la
    /// siguiente ronda, y 'results' se escribe únicamente al cerrar la
    /// PARTIDA completa ([finishBastaMatch]).
    @Default('letter') String roundPhase,
    /// Ronda actual de la partida (1-based). La avanza el host con
    /// `nextBastaRound`; el resto se sincroniza por el watcher.
    @Default(1) int currentRound,
    /// Total de rondas de la sala (el match es el COMPENDIO de todas ellas).
    @Default(1) int totalRounds,
    /// Puntos ACUMULADOS por jugador a través de TODAS las rondas
    /// (`uid → puntos`). Autoritativo: solo el host lo escribe
    /// (`commitBastaScores` / `finishBastaMatch`).
    @Default(<String, int>{}) Map<String, int> scores,
    /// Jugadores que TERMINARON su corrección de la ronda
    /// (`corrected[uid] = true`). Cada jugador lo escribe al terminar de vetar
    /// y pasa a su podio SIN esperar al host. Se resetea en cada ronda
    /// (`nextBastaRound`).
    @Default(<String, bool>{}) Map<String, bool> corrected,
    /// Jugadores que marcaron "Listo" en el podio de la ronda
    /// (`ready[uid] = true`). Se resetea en cada ronda (`nextBastaRound`);
    /// el host no avanza a la siguiente ronda hasta que TODOS los demás
    /// jugadores con respuestas han marcado Listo.
    @Default(<String, bool>{}) Map<String, bool> ready,
  }) = BastaMatch;

  bool get isPlaying => status == 'playing';
  bool get isWaiting => status == 'waiting';
  bool get isFinished => status == 'finished';

  /// Dirección de traducción resuelta desde [dictDirection] (modo duelo).
  ///
  /// Vive en la base para que los consumidores tipados como [Match] la usen
  /// sin patrón match previo. En [DuelMatch] se resuelve desde su propio
  /// `dictDirection`; en los demás modos devuelve el default `es-en` (mismo
  /// comportamiento que cuando el campo vivía denormalizado en todas las
  /// partidas).
  TranslationDirection get direction => switch (this) {
        final DuelMatch duel => TranslationDirection.fromKey(duel.dictDirection),
        _ => TranslationDirection.fromKey('es-en'),
      };

  /// Deserializa por discriminador textual `mode`, tal y como lo guarda RTDB
  /// en `activeMatches/{matchId}`.
  ///
  ///  - `'sprint'` -> [SprintMatch]
  ///  - `'duel'`   -> [DuelMatch]
  ///  - `'basta'`  -> [BastaMatch]
  ///  - cualquier otro/faltante -> [FormatException] clara.
  ///
  /// Debe ser una arrow function: freezed lo usa como señal (`ExpressionFunctionBody`)
  /// para emitir la serialización `json_serializable` de cada variante sellada.
  factory Match.fromJson(Map<String, dynamic> json) => switch (json['mode']) {
        'sprint' => _$SprintMatchFromJson(json),
        'duel' => _$DuelMatchFromJson(json),
        'basta' => _$BastaMatchFromJson(json),
        final other => throw FormatException(
            'Modo de partida desconocido en activeMatches: $other',
          ),
      };
}