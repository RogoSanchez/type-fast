import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../../core/utils/word_bank.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/room_player.dart';
import '../../domain/entities/room_visibility.dart';
import '../../domain/repositories/match_repository.dart';
import '../../domain/repositories/room_repository.dart';
import 'firebase_match_repository.dart';

/// Implementación de [RoomRepository] sobre Firebase Realtime Database.
///
/// Estructura del nodo `rooms/{roomId}` (convive con las salas efímeras del
/// matchmaking clásico, que siguen usando los campos `guest`/`guestName`):
///
/// ```jsonc
/// rooms/{roomId}: {
///   "host": "uid", "hostName": "string",
///   "mode": "duel" | "sprint",
///   "code": "ABCD", "visibility": "public" | "private",
///   "maxPlayers": 2, "timerSeconds": 60,
///   "status": "lobby" | "starting" | "closed",
///   "createdAt": 123,
///   "players": {
///     "uid": { "displayName": "...", "avatarId": "fox",
///              "isHost": true, "ready": true, "joinedAt": 123 }
///   },
///   "matchId": null
/// }
/// ```
///
/// Las validaciones de estado/llenado/modo ocurren dentro de transacciones
/// atómicas (`runTransaction`) para que dos jugadores no puedan unirse a la
/// vez a una sala llena ni colarse en una sala de otro modo.
///
/// El [WordBank] opcional se reenvía al [MatchRepository] interno encargado de
/// crear `activeMatches` (su generación de `wordList`/`text` vive ahí, no en
/// esta clase). Al igual que en [FirebaseMatchRepository], se inyecta para
/// poder sustituirlo en tests.
class FirebaseRoomRepository implements RoomRepository {
  FirebaseRoomRepository({
    FirebaseDatabase? database,
    WordBank? wordBank,
    MatchRepository? matchRepository,
    String? Function()? currentUid,
  })  : _db = database ?? FirebaseDatabase.instance,
        _matches =
            matchRepository ?? FirebaseMatchRepository(wordBank: wordBank),
        _currentUid = currentUid ?? _authUid;

  final FirebaseDatabase _db;
  final MatchRepository _matches;
  final String? Function() _currentUid;

  DatabaseReference get _rooms => _db.ref('rooms');

  static String? _authUid() => FirebaseAuth.instance.currentUser?.uid;

  @override
  Future<Room> createRoom({
    required String hostId,
    required String hostName,
    required String avatarId,
    required GameMode mode,
    required int maxPlayers,
    required int timerSeconds,
    required RoomVisibility visibility,
    String? dictDirection,
    String? category,
  }) async {
    final roomRef = _rooms.push();
    final roomId = roomRef.key!;
    final now = DateTime.now().millisecondsSinceEpoch;
    final code = FirebaseMatchRepository.randomRoomCode();

    // El host entra marcado como `ready: true`: el dueño de la sala no tiene
    // interruptor de "listo" (solo gestiona ajustes e inicio de partida).
    final hostPlayer = RoomPlayer(
      uid: hostId,
      displayName: hostName,
      avatarId: avatarId,
      isHost: true,
      ready: true,
      joinedAt: now,
    );

    await roomRef.set({
      'host': hostId,
      'hostName': hostName,
      'mode': mode.name,
      'code': code,
      'visibility': visibility.name,
      'maxPlayers': maxPlayers,
      'timerSeconds': timerSeconds,
      'dictDirection': dictDirection ?? 'es-en',
      'category': category ?? '',
      'status': 'lobby',
      'createdAt': now,
      'players': {
        hostId: _playerData(hostPlayer),
      },
      'matchId': null,
    });

    return Room(
      id: roomId,
      hostId: hostId,
      hostName: hostName,
      mode: mode,
      code: code,
      visibility: visibility,
      maxPlayers: maxPlayers,
      timerSeconds: timerSeconds,
      dictDirection: dictDirection ?? 'es-en',
      category: category ?? '',
      status: 'lobby',
      createdAt: now,
      players: {hostId: hostPlayer},
    );
  }

  @override
  Future<Room?> joinRoomByCode({
    required String code,
    required String uid,
    required String displayName,
    required String avatarId,
    GameMode? mode,
  }) async {
    // Buscar por código. Los códigos de 4 caracteres pueden colisionar en
    // teoría, así que se itera y se intenta unir a cada candidata.
    final snap = await _rooms
        .orderByChild('code')
        .equalTo(code)
        .once()
        .timeout(const Duration(seconds: 8));
    final value = snap.snapshot.value;
    if (value is! Map || value.isEmpty) return null;

    for (final entry in value.entries) {
      final roomId = entry.key as String;
      final joined = await _joinTransaction(
        roomId: roomId,
        uid: uid,
        displayName: displayName,
        avatarId: avatarId,
        mode: mode,
      );
      if (joined) return _readRoom(roomId);
    }
    return null;
  }

  @override
  Future<Room?> joinRoom({
    required String roomId,
    required String uid,
    required String displayName,
    required String avatarId,
    required GameMode mode,
  }) async {
    final joined = await _joinTransaction(
      roomId: roomId,
      uid: uid,
      displayName: displayName,
      avatarId: avatarId,
      mode: mode,
    );
    if (!joined) return null;
    return _readRoom(roomId);
  }

  /// Reserva un hueco en `players/{uid}` de forma atómica. Solo escribe si la
  /// sala sigue en `lobby` (no cerrada), no está llena, el modo coincide (si
  /// se provee) y el jugador aún no estaba dentro. El invitado entra con
  /// `ready: false`, como manda el flujo del lobby.
  Future<bool> _joinTransaction({
    required String roomId,
    required String uid,
    required String displayName,
    required String avatarId,
    GameMode? mode,
  }) async {
    final roomRef = _rooms.child(roomId);
    final result = await roomRef.runTransaction((data) {
      if (data is! Map) return Transaction.abort();

      // Sala cerrada (o en 'starting'): ya no admite jugadores.
      if (data['status'] != 'lobby') return Transaction.abort();

      final players = data['players'];
      if (players is! Map) return Transaction.abort();

      // Sala llena.
      final maxPlayers = (data['maxPlayers'] as num?)?.toInt() ?? 2;
      if (players.length >= maxPlayers) return Transaction.abort();

      // Modo distinto al esperado (solo aplica cuando el llamante lo exige).
      if (mode != null && data['mode'] != mode.name) {
        return Transaction.abort();
      }

      // El jugador ya estaba dentro.
      if (players[uid] != null) return Transaction.abort();

      players[uid] = _playerData(
        RoomPlayer(
          uid: uid,
          displayName: displayName,
          avatarId: avatarId,
          isHost: false,
          ready: false,
          joinedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      return Transaction.success(data);
    });
    return result.committed;
  }

  @override
  Stream<Room?> watchRoom(String roomId) {
    return _rooms.child(roomId).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return null;
      return _roomFromData(roomId, FirebaseMatchRepository.deepStringMap(value));
    });
  }

  @override
  Stream<List<Room>> watchPublicRooms(GameMode mode) {
    return _rooms
        .orderByChild('mode')
        .equalTo(mode.name)
        .onValue
        .map((event) {
          final value = event.snapshot.value;
          if (value is! Map) return const <Room>[];

          final rooms = <Room>[];
          for (final entry in value.entries) {
            if (entry.value is! Map) continue;
            final room = _roomFromData(
              entry.key as String,
              FirebaseMatchRepository.deepStringMap(entry.value as Map),
            );
            // Solo salas públicas que siguen esperando jugadores.
            if (room != null &&
                room.visibility == RoomVisibility.public &&
                room.status == 'lobby' &&
                !room.isFull) {
              rooms.add(room);
            }
          }
          rooms.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return rooms;
        });
  }

  @override
  Future<void> setReady(String roomId, String uid, bool ready) {
    return _rooms
        .child(roomId)
        .child('players')
        .child(uid)
        .update({'ready': ready});
  }

  @override
  Future<void> updateSettings(
    String roomId, {
    int? maxPlayers,
    int? timerSeconds,
    RoomVisibility? visibility,
    String? dictDirection,
    String? category,
  }) async {
    final updates = <String, Object?>{
      'maxPlayers': ?maxPlayers,
      'timerSeconds': ?timerSeconds,
      'visibility': ?visibility?.name,
      'dictDirection': ?dictDirection,
      'category': ?category,
    };
    if (updates.isEmpty) return;
    // Solo el host puede escribir estos campos (reglas de Firebase, T3).
    await _rooms.child(roomId).update(updates);
  }

  @override
  Future<String?> startMatch(String roomId) async {
    final authUid = _currentUid();
    if (authUid == null) return null;

    final room = await _readRoom(roomId);
    if (room == null) return null;

    // Validaciones del lado del host (las reglas de Firebase las refuerzan).
    if (room.hostId != authUid) return null;
    if (room.status != 'lobby') return null;
    if (room.matchId != null) return null;
    if (room.players.length < 2) return null;
    if (!room.allReady) return null;

    // Avisar al resto de clientes de que la partida está arrancando.
    await _rooms.child(roomId).update({'status': 'starting'});

    // El match se siembra con TODOS los jugadores de la sala (1v1 o N).
    final players = <String, String>{
      for (final p in room.players.values) p.uid: p.displayName,
    };

    final matchId = await _matches.createMatch(
      hostId: room.hostId,
      players: players,
      mode: room.mode,
      durationSeconds: room.timerSeconds,
      direction: room.direction,
      category: room.category,
    );
    // `linkMatchId` cierra la sala (status -> 'closed') y guarda el matchId.
    await _matches.linkMatchId(roomId, matchId);
    // Marca la partida como 'playing' con `startTimestamp` del servidor.
    await _matches.startMatch(matchId, room.timerSeconds);

    return matchId;
  }

  @override
  Future<void> leaveRoom(String roomId, String uid) async {
    // Transacción: si el que se va es el host se borra la sala entera; si es
    // un invitado solo se elimina su nodo de `players/{uid}`.
    await _rooms.child(roomId).runTransaction((data) {
      if (data is! Map) return Transaction.abort();
      final players = data['players'];
      if (players is! Map || players[uid] == null) return Transaction.abort();

      final isHost = (players[uid] as Map)['isHost'] == true;
      if (isHost) return Transaction.success(null);

      players.remove(uid);
      return Transaction.success(data);
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers de lectura / deserialización
  // ---------------------------------------------------------------------------

  Future<Room?> _readRoom(String roomId) async {
    final snap = await _rooms.child(roomId).once();
    final value = snap.snapshot.value;
    if (value is! Map) return null;
    return _roomFromData(roomId, FirebaseMatchRepository.deepStringMap(value));
  }

  /// Construye una [Room] desde el mapa crudo de Firebase inyectando los
  /// campos que viven fuera del JSON: `id` (key del nodo) y el `uid` de cada
  /// jugador (key de `players/{uid}`). Además mapea la key `host` (tal como
  /// se guarda en RTDB) al campo `hostId` que espera el modelo [Room].
  Room? _roomFromData(String roomId, Map<String, dynamic> data) {
    final playersData = data['players'];
    if (playersData is Map) {
      final players = <String, dynamic>{};
      playersData.forEach((key, value) {
        if (value is! Map) return;
        final player = Map<String, dynamic>.from(value);
        player['uid'] = key;
        players[key as String] = player;
      });
      data['players'] = players;
    }
    data['id'] = roomId;
    // `host` es la key real en RTDB; el modelo usa `hostId`.
    if (data['host'] != null) data['hostId'] = data['host'];
    return Room.fromJson(data);
  }

  /// Campos de un jugador tal como viven en `players/{uid}` (sin `uid`: la
  /// key del nodo ya lo identifica).
  static Map<String, dynamic> _playerData(RoomPlayer player) => {
        'displayName': player.displayName,
        'avatarId': player.avatarId,
        'isHost': player.isHost,
        'ready': player.ready,
        'joinedAt': player.joinedAt,
      };
}
