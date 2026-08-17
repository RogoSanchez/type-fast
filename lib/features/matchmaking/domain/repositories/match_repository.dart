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

  /// Fija la letra de la ronda actual de basta (la ruleta la decide):
  /// `letter` en el nodo de la partida. La letra llega en mayúscula.
  Future<void> setBastaLetter(String matchId, String letter);

  /// Registra un veto sobre la palabra de [ownerId]: la escribe [targetUserId]
  /// como votante en `vetoes/{ownerId}/{category}/{word}/{targetUserId} = true`.
  Future<void> vetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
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