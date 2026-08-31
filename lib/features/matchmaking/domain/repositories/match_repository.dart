import '../entities/game_mode.dart';
import '../entities/match.dart';
import '../../../../core/utils/translation_dictionary.dart';

abstract interface class MatchRepository {
  /// Busca una sala de espera libre para el modo indicado.
  /// Devuelve el id si existe, o `null` si no hay ninguna.
  Future<String?> findWaitingRoom(GameMode mode);

  /// Elimina salas abandonadas y partidas terminadas antiguas.
  Future<void> cleanupStaleRooms();

  /// Crea una sala de espera para buscar rival.
  Future<String> createRoom({
    required String userId,
    required String displayName,
    required GameMode mode,
  });

  /// Un segundo jugador intenta unirse a una sala existente de forma
  /// atómica (reserva el hueco de invitado o falla si ya está ocupado).
  /// Devuelve `true` si logró unirse, `false` si la sala ya estaba llena
  /// o cerrada (el llamante debe buscar otra sala o crear una nueva).
  Future<bool> joinRoom({
    required String roomId,
    required String userId,
    required String displayName,
  });

  /// Espera a que el host cree la partida y devuelve su `matchId`.
  Future<String?> waitForMatchId(String roomId);

  /// Lee los datos de la sala (usado por el host al detectar rival).
  Future<RoomGuest> getRoomGuest(String roomId);

  /// Lee el código corto y único de la sala para mostrarlo en el UI.
  Future<String> getRoomCode(String roomId);

  /// Espera (máximo [timeout]) a que un rival se una a la sala.
  /// Devuelve `true` si el rival llegó, `false` si se agotó el tiempo.
  Future<bool> waitForRival(String roomId, {Duration timeout = const Duration(seconds: 45)});

  /// Crea la partida activa y devuelve su `matchId`.
  ///
  /// [players] es el mapa `uid → displayName` de TODOS los participantes
  /// (2 para el flujo legacy 1v1; N para las salas de varios jugadores).
  ///
  /// Los parámetros de basta ([letter], [answers], [vetoes], [rounds] y
  /// [categories]) son opcionales: solo se persisten en el modo basta y el
  /// resto de modos (duel/sprint) no los usa.
  Future<String> createMatch({
    required String hostId,
    required Map<String, String> players,
    required GameMode mode,
    required int durationSeconds,
    // Sólo para el modo duelo: dirección del diccionario y categoría
    // (nullable en sprint).
    TranslationDirection? direction,
    String? category,
    int? roundCount,
    // Sólo para el modo basta (opcionales).
    String? letter,
    Map<String, Map<String, String>>? answers,
    Map<String, Map<String, Map<String, bool>>>? vetoes,
    int? rounds,
    List<String>? categories,
  });

  /// Guarda el `matchId` dentro de la sala (para que el invitado lo lea).
  Future<void> linkMatchId(String roomId, String matchId);

  /// Escucha el estado en vivo de una partida.
  Stream<Match?> watchMatch(String matchId);

  /// Pone la partida en estado 'playing' con countdown inicial.
  Future<void> startMatch(String matchId, int durationSeconds);

  /// Registra la respuesta de un jugador en basta:
  /// `answers/{userId}/{category} = word`.
  Future<void> submitAnswer(
    String matchId, {
    required String userId,
    required String category,
    required String word,
  });

  /// Fija la letra de la ronda actual de basta (la ruleta la decide) y
  /// arranca la fase de juego: escribe `letter`, `roundPhase='playing'` y
  /// `roundStartAt` (instante de servidor en que ambos arrancan el timer).
  /// La letra llega en mayúscula.
  Future<void> setBastaLetter(
    String matchId,
    String letter, {
    required int roundStartAt,
  });

  /// Publica la semilla de la ruleta de basta (`letterSeed`) junto con el
  /// instante de arranque de la animación en tiempo de SERVIDOR ([startAt],
  /// ms epoch) para que TODOS los dispositivos reproduzcan la MISMA animación,
  /// aterricen en la misma letra y arranquen a la vez. NO cambia la fase (el
  /// nodo sigue en 'letter' hasta que el host fija la letra).
  Future<void> setBastaLetterSeed(
    String matchId,
    int seed, {
    required int startAt,
  });

  /// Hora actual en tiempo de SERVIDOR (ms epoch), sin depender del reloj
  /// local del dispositivo (evita desfases al sincronizar la ruleta entre
  /// dispositivos).
  Future<int> serverTimeMillis();

  /// Calcula y cachea el offset servidor-reloj local para que
  /// [serverTimeMillis] sea instantánea en el momento de la ruleta. No-op si
  /// ya está calculado.
  Future<void> prewarmServerTime();

  /// Versión SÍNCRONA de [serverTimeMillis]: hora de servidor corregida con
  /// el offset ya cacheado por [prewarmServerTime]/[serverTimeMillis]. Para
  /// UI que necesita leer "la hora común" en cada rebuild (p. ej. una cuenta
  /// atrás) sin poder esperar un `Future`. Si el offset aún no se cacheó,
  /// cae al reloj local sin corregir (mismo fallback que [serverTimeMillis]
  /// antes del primer prewarm) — nunca se usa el reloj local a propósito
  /// para decidir sincronización entre dispositivos.
  int correctedNowMillis();

  /// Escribe la fase COMPARTIDA de la ronda en el nodo (`roundPhase`):
  /// 'correcting' (quien detiene el reloj, fin GLOBAL de ronda) o 'results'
  /// (el host cierra la corrección). El resto de clientes la detecta por el
  /// stream y avanza en bloque.
  Future<void> setBastaPhase(String matchId, String roundPhase);

  /// Registra un veto sobre la palabra de [ownerId]: la escribe [targetUserId]
  /// como votante en `vetoes/{ownerId}/{category}/{word}/{targetUserId} = true`.
  Future<void> vetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  });

  /// Quita un veto de [targetUserId] sobre la palabra de [ownerId]: elimina el
  /// nodo `vetoes/{ownerId}/{category}/{word}/{targetUserId}`.
  Future<void> unvetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  });

  /// Persiste el mapa COMPLETO de puntos ACUMULADOS por jugador
  /// (`scores` en el nodo del match). Autoritativo: solo el host lo escribe al
  /// cerrar cada corrección ([scores] va acumulando rondas).
  Future<void> commitBastaScores(
    String matchId, {
    required Map<String, int> scores,
  });

  /// El host avanza a la siguiente ronda de basta: escribe `currentRound`,
  /// `roundPhase='letter'`, `letter=''` y BORRA el round-local de la ronda
  /// anterior ([answers], [vetoes], [corrected] y [ready] del podio).
  Future<void> nextBastaRound(
    String matchId, {
    required int currentRound,
  });

  /// Marca que el jugador [userId] TERMINÓ su corrección de la ronda
  /// (`corrected/{userId} = true`): a partir de ahí pasa a su podio sin
  /// esperar al host. Lo escribe CUALQUIER jugador al terminar de vetar.
  Future<void> setBastaCorrected(
    String matchId, {
    required String userId,
  });

  /// Marca "Listo" a [userId] en el podio de la ronda (`ready/{userId} =
  /// true`): terminó de ver los resultados. Cuando TODOS los demás jugadores
  /// lo marcan, el host puede avanzar de ronda o cerrar la partida.
  Future<void> setBastaReady(
    String matchId, {
    required String userId,
  });

  /// Cierra la PARTIDA completa de basta (última ronda): escribe
  /// `roundPhase='results'`, `scores` (finales), `status='finished'`,
  /// `winnerId` y `finishedAt`, y elimina la sala asociada si hay [roomId].
  ///
  /// [winnerId] es `null` cuando la partida termina en empate.
  Future<void> finishBastaMatch(
    String matchId, {
    String? roomId,
    required String? winnerId,
    required Map<String, int> finalScores,
  });

  /// Actualiza el progreso de un jugador en la partida.
  Future<void> updatePlayerState(
    String matchId, {
    required String userId,
    required MatchSnapshot snapshot,
  });

  /// Determina de forma autoritativa al ganador de la partida y lo escribe
  /// en `activeMatches/{matchId}/winnerId` (solo si aún no está asignado).
  ///
  /// Usa una transacción para que ambos clientes calculen el mismo ganador a
  /// partir del estado de la partida, evitando desacuerdos/manipulación.
  /// Devuelve el `winnerId` resultante (puede ser `null` si aún no hay ganador
  /// determinable, p. ej. el modo Sprint escribe en revisión).
  Future<String?> resolveWinner(
    String matchId, {
    required String userId,
    required GameMode mode,
  });

  /// Marca la partida como finalizada y elimina la sala asociada.
  Future<void> finishMatch(String matchId, {String? roomId});

  Future<void> leaveRoom(String roomId);
}

/// Datos del rival que se unió a la sala.
class RoomGuest {
  const RoomGuest({required this.id, required this.displayName});

  final String id;
  final String displayName;
}

/// Estado del jugador que el cliente reporta al servidor.
class MatchSnapshot {
  const MatchSnapshot({
    required this.displayName,
    required this.progress,
    required this.currentIndex,
    required this.errors,
    required this.wpm,
    required this.finished,
    this.finishTimestamp = 0,
    this.score = 0,
    this.skips = 0,
  });

  final String displayName;
  final double progress;
  final int currentIndex;
  final int errors;
  final double wpm;
  final bool finished;
  final int finishTimestamp;
  final int score;

  /// Cambios de palabra ('no la sé' / skip) en el modo duelo. Cuenta como
  /// desempate cuando ambos jugadores acaban con el mismo número de aciertos.
  final int skips;

  MatchSnapshot copyWith({
    bool? finished,
    int? finishTimestamp,
    int? score,
    double? wpm,
    int? currentIndex,
    int? errors,
    double? progress,
    int? skips,
  }) =>
      MatchSnapshot(
        displayName: displayName,
        progress: progress ?? this.progress,
        currentIndex: currentIndex ?? this.currentIndex,
        errors: errors ?? this.errors,
        wpm: wpm ?? this.wpm,
        finished: finished ?? this.finished,
        finishTimestamp: finishTimestamp ?? this.finishTimestamp,
        score: score ?? this.score,
        skips: skips ?? this.skips,
      );

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'progress': progress,
        'currentIndex': currentIndex,
        'errors': errors,
        'wpm': wpm,
        'finished': finished,
        'finishTimestamp': finishTimestamp,
        'score': score,
        'skips': skips,
      };
}