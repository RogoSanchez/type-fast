import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../../core/utils/word_bank.dart';
import '../../domain/host_recovery.dart';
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
///   "status": "lobby" | "starting" | "closed" | "paused",
///   "createdAt": 123,
///   "hostDisconnectedAt": 123 | null,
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
/// La guardia [onDisconnect] del host (Camino A) deja la sala en `paused` al
/// caer la conexión ANTES de iniciarse la partida, dándole una ventana de
/// [hostRecoveryGrace] para reconectar; pasado ese tiempo la sala se borra.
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

  /// Ventana de gracia para reconexión del host tras una caída breve de red
  /// (Camino A). Si la sala sigue en `paused` pasado este tiempo, se borra.
  static const Duration hostRecoveryGrace = kHostRecoveryGrace;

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
    int? rounds,
    List<String>? categories,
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

    // Campos del modo basta (defaults retrocompatibles con duel/sprint).
    final resolvedRounds = rounds ?? 5;
    final resolvedCategories = categories ?? const <String>[];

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
      'rounds': resolvedRounds,
      if (resolvedCategories.isNotEmpty) 'categories': resolvedCategories,
      'status': 'lobby',
      'createdAt': now,
      'players': {
        hostId: _playerData(hostPlayer),
      },
      'matchId': null,
    });

    // Guardia de desconexión (Camino A): si el host pierde la conexión ANTES
    // de iniciar la partida (crash, kill, red), el servidor NO borra la sala
    // al instante: la deja en `status: 'paused'` con `hostDisconnectedAt`
    // (invisible en listados y sin admitir joins). Así, un host con una caída
    // breve de red puede recuperar su sala al reconectar ([recoverHostRoom]).
    // La guardia se cancela cuando la partida arranca ([linkMatchId]) o si el
    // host se va explícitamente ([leaveRoom]).
    await _registerDisconnectGuard(roomRef);

    return switch (mode) {
      GameMode.sprint => Room.sprint(
          id: roomId,
          hostId: hostId,
          hostName: hostName,
          mode: mode,
          code: code,
          visibility: visibility,
          maxPlayers: maxPlayers,
          timerSeconds: timerSeconds,
          status: 'lobby',
          createdAt: now,
          players: {hostId: hostPlayer},
        ),
      GameMode.duel => Room.duel(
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
        ),
      GameMode.basta => Room.basta(
          id: roomId,
          hostId: hostId,
          hostName: hostName,
          mode: mode,
          code: code,
          visibility: visibility,
          maxPlayers: maxPlayers,
          timerSeconds: timerSeconds,
          rounds: resolvedRounds,
          categories: resolvedCategories,
          status: 'lobby',
          createdAt: now,
          players: {hostId: hostPlayer},
        ),
    };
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

  /// Reserva un hueco en `players/{uid}` con escritura directa al nodo del
  /// jugador. No usa transacción en `rooms/{roomId}` porque la regla `.write`
  /// de ese nivel solo permite al host; el invitado escribe en su propio
  /// `players/{uid}` (regla `players/$uid`), donde sí tiene permiso.
  /// Las validaciones (lobby, cupo, modo) se chequean con lectura previa y las
  /// reglas refuerzan `status == 'lobby'` en el servidor.
  Future<bool> _joinTransaction({
    required String roomId,
    required String uid,
    required String displayName,
    required String avatarId,
    GameMode? mode,
  }) async {
    final snap = await _rooms.child(roomId).once();
    final data = snap.snapshot.value;
    if (data is! Map) return false;
    if (data['status'] != 'lobby') return false;
    final players = data['players'];
    if (players is! Map) return false;
    final maxPlayers = (data['maxPlayers'] as num?)?.toInt() ?? 2;
    if (players.length >= maxPlayers) return false;
    if (mode != null && data['mode'] != mode.name) return false;
    if (players[uid] != null) return false;
    try {
      await _rooms.child(roomId).child('players').child(uid).set(
            _playerData(
              RoomPlayer(
                uid: uid,
                displayName: displayName,
                avatarId: avatarId,
                isHost: false,
                ready: false,
                joinedAt: DateTime.now().millisecondsSinceEpoch,
              ),
            ),
          );
      return true;
    } catch (_) {
      return false;
    }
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
    int? rounds,
    List<String>? categories,
  }) async {
    final updates = <String, Object?>{
      'maxPlayers': ?maxPlayers,
      'timerSeconds': ?timerSeconds,
      'visibility': ?visibility?.name,
      'dictDirection': ?dictDirection,
      'category': ?category,
      'rounds': ?rounds,
      'categories': ?categories,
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

    try {
      final matchId = await _matches.createMatch(
        hostId: room.hostId,
        players: players,
        mode: room.mode,
        durationSeconds: room.timerSeconds,
        direction: room.direction,
        category: room.category,
        // Campos del modo basta heredados de la sala: el match arranca con la
        // letra vacía (la ruleta la fija después vía `setBastaLetter`) y con
        // las categorías de la ronda. En duel/sprint se ignoran.
        rounds: room.rounds,
        categories: room.categories,
      );
      // `linkMatchId` cierra la sala (status -> 'closed') y guarda el matchId.
      await _matches.linkMatchId(roomId, matchId);
      // Marca la partida como 'playing' con `startTimestamp` del servidor.
      await _matches.startMatch(matchId, room.timerSeconds);

      return matchId;
    } catch (_) {
      // Crear el match falló DESPUÉS de anunciar 'starting' (diccionario que no
      // carga, corte de red…). Sin esto la sala se queda en 'starting' para
      // siempre y TODOS los jugadores ven "preparando partida" sin salida.
      await _rooms.child(roomId).update({'status': 'lobby'});
      rethrow;
    }
  }

  @override
  Future<void> leaveRoom(String roomId, String uid) async {
    // El host borra la sala entera (tiene `.write` en `rooms/{roomId}`); el
    // invitado solo elimina su propio nodo `players/{uid}` (tiene `.write`
    // ahí, pero no en el nivel de la sala).
    final snap = await _rooms.child(roomId).once();
    final data = snap.snapshot.value;
    if (data is Map) {
      final players = data['players'];
      final node = players is Map ? players[uid] : null;
      if (node is Map && node['isHost'] == true) {
        await _rooms.child(roomId).remove();
      } else if (node != null) {
        try {
          await _rooms.child(roomId).child('players').child(uid).remove();
        } catch (_) {
          // La sala ya no existe o las reglas lo impidieron: salir igual.
        }
      }
    }

    // Si la sala quedó borrada (la dejó el host), cancelar la guardia
    // onDisconnect pendiente: si no, al desconectarse el SDK la RECREARÍA como
    // un stub `paused` (el `update` de la guardia crea la ruta). Es seguro
    // llamarlo siempre: solo cancela operaciones de la conexión actual, y el
    // invitado nunca registró una guardia en esta sala.
    final roomRef = _rooms.child(roomId);
    try {
      await roomRef.onDisconnect().cancel();
    } catch (_) {
      // Best-effort: la guardia caduca con la conexión de todas formas.
    }
  }

  /// Guardia de desconexión del host (Camino A, fase 1).
  ///
  /// Al caer la conexión del host, el servidor deja la sala en
  /// `status: 'paused'` + `hostDisconnectedAt` (marca de tiempo del servidor)
  /// en vez de borrarla: la saca del listado público y deja de admitir
  /// jugadores al instante, pero conserva la sala por si el host vuelve
  /// dentro de la ventana [hostRecoveryGrace].
  static Future<void> _registerDisconnectGuard(
    DatabaseReference roomRef,
  ) async {
    try {
      await roomRef.onDisconnect().update({
        'status': 'paused',
        'hostDisconnectedAt': ServerValue.timestamp,
      });
    } catch (_) {
      // Best-effort: si no se pudo registrar (red muy inestable justo tras
      // crear), la sala huérfana la purgará cleanupStaleRooms.
    }
  }

  /// Recupera la sala del HOST tras una desconexión breve (Camino A).
  ///
  /// La guardia `onDisconnect` deja la sala en `status: 'paused'` con
  /// `hostDisconnectedAt` en vez de borrarla al instante. Al reconectar, el
  /// host llama a este método:
  ///  - Si la desconexión tiene menos de [hostRecoveryGrace]: restaura
  ///    `status: 'lobby'`, limpia `hostDisconnectedAt` y re-registra la guardia
  ///    onDisconnect (el SDK solo la dispara una vez por conexión).
  ///  - Si lleva más: la sala ya no sirve y se borra.
  /// No-op si la sala ya no existe o no está en `paused`.
  @override
  Future<void> recoverHostRoom(String roomId) async {
    final roomRef = _rooms.child(roomId);
    final snap = await roomRef.once();
    final value = snap.snapshot.value;
    if (value is! Map) return; // la sala ya no existe
    if (value['status'] != 'paused') return; // solo se recuperan salas en pausa

    final disconnectedAt = (value['hostDisconnectedAt'] as num?)?.toInt() ?? 0;
    final age = DateTime.now().millisecondsSinceEpoch - disconnectedAt;

    if (age >= 0 && age < hostRecoveryGrace.inMilliseconds) {
      // Reconexión rápida: restaurar el lobby y volver a armar la guardia
      // (el SDK solo dispara onDisconnect UNA vez por conexión).
      await roomRef.update({
        'status': 'lobby',
        'hostDisconnectedAt': null,
      });
      await _registerDisconnectGuard(roomRef);
    } else {
      // Desconexión prolongada: la sala ya no sirve y se borra.
      await deleteHostRoom(roomId);
    }
  }

  @override
  Future<void> deleteHostRoom(String roomId) async {
    final roomRef = _rooms.child(roomId);
    try {
      await roomRef.onDisconnect().cancel();
    } catch (_) {
      // Best-effort: la guardia caduca con la conexión de todas formas.
    }
    await roomRef.remove();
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
