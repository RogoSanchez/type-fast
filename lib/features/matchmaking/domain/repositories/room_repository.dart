import '../entities/game_mode.dart';
import '../entities/room.dart';
import '../entities/room_visibility.dart';

/// Contrato del repositorio de salas persistentes (lobby pre-partida).
///
/// A diferencia de las salas efímeras de matchmaking (1 invitado, sin UI),
/// estas salas viven en `rooms/{roomId}` con una lista de `players/{uid}`,
/// estado `lobby | starting | closed` y ajustes configurables por el host.
abstract interface class RoomRepository {
  /// Crea una sala nueva con el host como primer jugador (`isHost: true`,
  /// `ready: true`) y devuelve la [Room] creada.
  Future<Room> createRoom({
    required String hostId,
    required String hostName,
    required String avatarId,
    required GameMode mode,
    required int maxPlayers,
    required int timerSeconds,
    required RoomVisibility visibility,
    // Configuración del modo duelo (dirección del diccionario + categoría);
    // se ignora en sprint.
    String? dictDirection,
    String? category,
    // Configuración del modo basta (número de rondas + categorías de la
    // ronda); se ignora en duel y sprint.
    int? rounds,
    List<String>? categories,
  });

  /// Busca una sala por su `code` de 4 caracteres y se une a ella de forma
  /// atómica. Devuelve la [Room] actualizada, o `null` si el código no existe
  /// o la sala ya no admite jugadores (cerrada/llena).
  ///
  /// Si se provee [mode], se valida dentro de la transacción que coincida con
  /// el modo de la sala (protección ante códigos reutilizados).
  Future<Room?> joinRoomByCode({
    required String code,
    required String uid,
    required String displayName,
    required String avatarId,
    GameMode? mode,
  });

  /// Se une a una sala pública por su `roomId`. Valida dentro de la
  /// transacción atómica que la sala no esté cerrada, no esté llena y que su
  /// modo coincida con [mode] (obligatorio para salas públicas: el llamante
  /// navega el listado de un modo concreto). Devuelve la [Room] actualizada o
  /// `null` si no se pudo unir.
  Future<Room?> joinRoom({
    required String roomId,
    required String uid,
    required String displayName,
    required String avatarId,
    required GameMode mode,
  });

  /// Escucha los cambios en vivo de una sala (null si ya no existe).
  Stream<Room?> watchRoom(String roomId);

  /// Lista en vivo de salas públicas del modo indicado que siguen en `lobby`
  /// y con hueco libre (sin sala llena ni cerrada).
  Stream<List<Room>> watchPublicRooms(GameMode mode);

  /// Cambia el estado `ready` del jugador [uid] dentro de la sala.
  /// Solo el propio jugador puede marcar su propio `ready` (reglas T3).
  Future<void> setReady(String roomId, String uid, bool ready);

  /// Actualiza los ajustes de la sala. Solo el host puede escribir estos
  /// campos (las reglas de Firebase lo refuerzan en T3).
  Future<void> updateSettings(
    String roomId, {
    int? maxPlayers,
    int? timerSeconds,
    RoomVisibility? visibility,
    // Configuración del modo duelo (dirección del diccionario + categoría);
    // se ignora en sprint.
    String? dictDirection,
    String? category,
    // Configuración del modo basta (número de rondas + categorías de la
    // ronda); se ignora en duel y sprint.
    int? rounds,
    List<String>? categories,
  });

  /// El host inicia la partida: valida `host == auth`, todos `ready`, mínimo
  /// 2 jugadores, sala abierta y sin `matchId` previo; crea `activeMatches`
  /// reutilizando la lógica de `createMatch` + `linkMatchId` + `startMatch`
  /// del repositorio de partidas y devuelve el `matchId` (o `null` si falló).
  Future<String?> startMatch(String roomId);

  /// Un jugador abandona la sala: si es el host la sala entera se borra; si es
  /// un invitado solo se quita de `players/{uid}`.
  Future<void> leaveRoom(String roomId, String uid);

  /// Purga la sala del HOST por decisión explícita (Camino A): el usuario
  /// rechaza la recuperación o expiró la ventana de gracia sin respuesta.
  /// Borra el nodo `rooms/{roomId}` completo y cancela la guardia onDisconnect
  /// pendiente para que no lo re-cree como un stub `paused`.
  Future<void> deleteHostRoom(String roomId);

  /// Recupera la sala del HOST tras una desconexión breve (Camino A).
  ///
  /// La guardia `onDisconnect` deja la sala en `status: 'paused'` con
  /// `hostDisconnectedAt` en vez de borrarla al instante. Al reconectar, el
  /// host llama a este método:
  ///  - Si la desconexión tiene menos de 1 min: restaura `status: 'lobby'`,
  ///    limpia `hostDisconnectedAt` y re-registra la guardia onDisconnect
  ///    (el SDK solo la dispara una vez por conexión).
  ///  - Si lleva más de 1 min: la sala ya no sirve y se borra (deleteHostRoom).
  /// No-op si la sala ya no existe o no está en `paused`.
  Future<void> recoverHostRoom(String roomId);
}
