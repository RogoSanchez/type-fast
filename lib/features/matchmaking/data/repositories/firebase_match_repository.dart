import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:firebase_database/firebase_database.dart';
import 'package:type_fast/core/utils/ranking.dart';

import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/utils/word_bank.dart';
import '../../application/practice_launcher.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/translation_round.dart';
import '../../domain/repositories/match_repository.dart';

/// Implementación de [MatchRepository] sobre Firebase Realtime Database.
///
/// Estructura:
///   rooms/{roomId}          -> cola de emparejamiento
///   activeMatches/{matchId} -> estado en vivo de la partida
class FirebaseMatchRepository implements MatchRepository {
  FirebaseMatchRepository({
    FirebaseDatabase? database,
    WordBank? wordBank,
    TranslationDictionary? dictionary,
    fa.FirebaseAuth? auth,
  })  : _db = database ?? FirebaseDatabase.instance,
        _words = wordBank ?? WordBank(),
        _dict = dictionary ?? TranslationDictionary(),
        _auth = auth ?? fa.FirebaseAuth.instance;

  final FirebaseDatabase _db;
  final WordBank _words;
  final TranslationDictionary _dict;
  final fa.FirebaseAuth _auth;

  /// Offset servidor-reloj local cacheado (`/.info/serverTimeOffset`). Se
  /// calcula una sola vez (prewarm) para que [serverTimeMillis] sea instantánea
  /// en el momento crítico del arranque de la ruleta (no dependa de la red).
  int? _serverOffset;

  DatabaseReference get _rooms => _db.ref('rooms');
  DatabaseReference _activeMatches([String? id]) =>
      _db.ref('activeMatches/${id ?? ''}');

  /// Lee el nodo del match o `null` si no existe / no se puede leer.
  Future<Map<String, dynamic>?> _readMatch(String matchId) async {
    try {
      final snap = await _activeMatches(matchId)
          .once()
          .timeout(const Duration(seconds: 8));
      final value = snap.snapshot.value;
      return value is Map ? Map<String, dynamic>.from(value) : null;
    } catch (_) {
      return null;
    }
  }

  /// Las reglas solo dejan escribir la raíz del match al crear; cada hijo
  /// tiene su propia regla (`hostId` para campos del host, pertenencia a
  /// `players` para el resto). Verificar el rol ANTES de escribir evita
  /// intentar escrituras denegadas (`Permission denied`).
  bool _isMatchHost(Map<String, dynamic> match, String uid) =>
      match['hostId'] == uid;

  bool _isMatchMember(Map<String, dynamic> match, String uid) {
    if (match['hostId'] == uid) return true;
    final players = match['players'];
    return players is Map && players.containsKey(uid);
  }

  @override
  Future<String?> findWaitingRoom(GameMode mode) async {
    final snap = await _rooms
        .orderByChild('mode')
        .equalTo(mode.name)
        .once()
        .timeout(const Duration(seconds: 8));

    final value = snap.snapshot.value;
    if (value is! Map) return null;

    final now = DateTime.now().millisecondsSinceEpoch;
    for (final entry in value.entries) {
      final data = Map<String, dynamic>.from(entry.value as Map);
      final createdAt = (data['createdAt'] as num?)?.toInt() ?? 0;
      // Solo salas realmente en espera: abiertas, sin invitado, sin partida
      // enlazada y no demasiado viejas. Las salas cerradas o ya usadas
      // (con match) se descartan para no unirse a partidas terminadas.
      if (data['status'] != 'closed' &&
          data['status'] != 'paused' &&
          data['guest'] == null &&
          data['matchId'] == null &&
          now - createdAt < 60000) {
        return entry.key as String;
      }
    }
    return null;
  }

  /// Elimina basura acumulada de forma conservadora para no romper el flujo:
  /// - Salas legacy abandonadas: `open` (>60s) que aún no tienen invitado
  ///   (nadie está emparejándose sobre ellas).
  /// - Salas en `paused` (host desconectado) que superan el minuto de gracia:
  ///   el host no volvió, ya no son recuperables.
  /// - Salas que ya tienen `matchId` (partida creada) y llevan más de 5 min
  ///   (ya jugadas / huérfanas).
  /// No borra salas de lobby activas (`lobby`), salas con `guest` asignado (en
  /// pleno proceso de emparejado), ni partidas activas (status != 'finished').
  @override
  Future<void> cleanupStaleRooms() async {
    // Solo se limpian salas/partidas propias: borrar las de otro host está
    // denegado por reglas y ensucia el log con `Permission denied`.
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final now = DateTime.now().millisecondsSinceEpoch;

    // 1) Limpieza de salas propias: solo legacy abandonadas, paused vencidas
    //    o partidas antiguas ya cerradas.
    final roomsSnap = await _rooms.once().timeout(const Duration(seconds: 8));
    final rooms = roomsSnap.snapshot.value;
    if (rooms is Map) {
      for (final entry in rooms.entries) {
        final data = Map<String, dynamic>.from(entry.value as Map);
        if (data['host'] != uid) continue;
        final status = data['status'] as String?;
        final createdAt = (data['createdAt'] as num?)?.toInt() ?? 0;
        final hasGuest = data['guest'] != null;
        final hasMatch = data['matchId'] != null;
        // Legacy: sala 'open' esperando rival que nadie encontró en 60s.
        final abandonedLegacy =
            status == 'open' && !hasGuest && !hasMatch && now - createdAt > 60000;
        // Camino A: host desconectado que no volvió en el minuto de gracia.
        final disconnectedAt = (data['hostDisconnectedAt'] as num?)?.toInt() ?? 0;
        final stalePaused =
            status == 'paused' && disconnectedAt > 0 && now - disconnectedAt > 60000;
        final orphanedMatch = hasMatch && now - createdAt > 300000;
        if (abandonedLegacy || stalePaused || orphanedMatch) {
          try {
            await _rooms.child(entry.key as String).remove();
          } catch (_) {}
        }
      }
    }

    // 2) Limpieza de partidas propias: solo las ya finalizadas hace más de
    //    5 min en las que participé.
    final matchesSnap = await _db
        .ref('activeMatches')
        .once()
        .timeout(const Duration(seconds: 8));
    final matches = matchesSnap.snapshot.value;
    if (matches is Map) {
      for (final entry in matches.entries) {
        final data = Map<String, dynamic>.from(entry.value as Map);
        final players = data['players'];
        final involved =
            data['hostId'] == uid || (players is Map && players.containsKey(uid));
        if (!involved) continue;
        final status = data['status'] as String?;
        final finishedAt = (data['finishedAt'] as num?)?.toInt() ?? 0;
        if (status == 'finished' && now - finishedAt > 300000) {
          try {
            await _db.ref('activeMatches/${entry.key}').remove();
          } catch (_) {}
        }
      }
    }
  }

  @override
  Future<String> createRoom({
    required String userId,
    required String displayName,
    required GameMode mode,
  }) async {
    final roomRef = _rooms.push();
    await roomRef.set({
      'host': userId,
      'hostName': displayName,
      'mode': mode.name,
      'status': 'open',
      // Código corto legible y único por sala (para mostrar en el UI). NO se
      // deriva del push-id, porque Firebase codifica el timestamp en el
      // prefijo del id y todas las salas creadas a la vez parecerían iguales.
      'code': _randomRoomCode(),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
    // Guardia de desconexión (Camino A): al caer el host, la sala pasa a
    // `paused` en vez de borrarse al instante. `findWaitingRoom`/`joinRoom`
    // la excluyen, y `cleanupStaleRooms` la purga a los 1 min de gracia.
    await _registerDisconnectGuard(roomRef);
    return roomRef.key!;
  }

  /// Guardia de desconexión del host (Camino A, fase 1): marca la sala como
  /// `paused` + `hostDisconnectedAt` al caer la conexión del host.
  static Future<void> _registerDisconnectGuard(
    DatabaseReference roomRef,
  ) async {
    try {
      await roomRef.onDisconnect().update({
        'status': 'paused',
        'hostDisconnectedAt': ServerValue.timestamp,
      });
    } catch (_) {
      // Best-effort: la purga la hace cleanupStaleRooms.
    }
  }

  @override
  Future<bool> joinRoom({
    required String roomId,
    required String userId,
    required String displayName,
  }) async {
    final roomRef = _rooms.child(roomId);
    // Reserva el hueco de invitado de forma atómica: solo escribe si la sala
    // aún está libre (sin invitado y sin partida enlazada). Esto evita que dos
    // jugadores se unan a la vez (ghost / doble match).
    final result = await roomRef.runTransaction((data) {
      if (data is! Map) return Transaction.abort();
      // Solo se unen a una sala abierta, sin invitado, sin partida enlazada y
      // con el host conectado (las salas `paused` están en la ventana de
      // reconexión del host y no admiten jugadores).
      if (data['status'] == 'closed' ||
          data['status'] == 'paused' ||
          data['guest'] != null ||
          data['matchId'] != null) {
        return Transaction.abort();
      }
      data['guest'] = userId;
      data['guestName'] = displayName;
      // En cuanto entra el rival, la sala se cierra: ya no puede ser
      // reencontrada ni reutilizada por futuros matchmaking.
      data['status'] = 'closed';
      return Transaction.success(data);
    });

    return result.committed;
  }

  @override
  Future<bool> waitForRival(
    String roomId, {
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final completer = Completer<bool>();
    late final StreamSubscription sub;

    sub = _rooms.child(roomId).onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is Map && data['guest'] != null && !completer.isCompleted) {
        completer.complete(true);
      }
    });

    try {
      return await completer.future.timeout(timeout, onTimeout: () => false);
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<RoomGuest> getRoomGuest(String roomId) async {
    final snap = await _rooms.child(roomId).once();
    final data = Map<String, dynamic>.from(snap.snapshot.value as Map);
    return RoomGuest(
      id: data['guest'] as String,
      displayName: (data['guestName'] as String?) ?? 'Rival',
    );
  }

  /// Lee el código corto y único de la sala (definido en [createRoom]).
  @override
  Future<String> getRoomCode(String roomId) async {
    final snap = await _rooms.child(roomId).once();
    final data = snap.snapshot.value;
    if (data is! Map) return '';
    return (data['code'] as String?) ?? '';
  }

  /// Genera un código de 4 caracteres legible (sin I/O/1/0 ambiguos).
  static String _randomRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    return List.generate(4, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  @override
  Future<String?> waitForMatchId(String roomId) async {
    final controller = StreamController<String?>();
    late final StreamSubscription sub;

    sub = _rooms.child(roomId).onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is Map && data['matchId'] != null && !controller.isClosed) {
        controller.add(data['matchId'] as String);
        controller.close();
      }
    });

    try {
      return await controller.stream.first.timeout(
        const Duration(seconds: 30),
        onTimeout: () => null,
      );
    } catch (_) {
      return null;
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<String> createMatch({
    required String hostId,
    required Map<String, String> players,
    required GameMode mode,
    required int durationSeconds,
    TranslationDirection? direction,
    String? category,
    int? roundCount,
    String? letter,
    Map<String, Map<String, String>>? answers,
    Map<String, Map<String, Map<String, bool>>>? vetoes,
    int? rounds,
    List<String>? categories,
  }) async {
    final matchRef = _activeMatches().push();
    final matchId = matchRef.key!;

    // Palabras/frases/rondas obtenidas del diccionario empaquetado.
    final wordList = mode == GameMode.sprint ? await _words.randomWords(60) : null;
    final translationRounds = mode == GameMode.duel
        ? await _buildRounds(
            direction ?? TranslationDirection.esToEn,
            category: category,
            count: roundCount ?? 26,
          )
        : null;

    // Siembra a TODOS los participantes (1v1 o N jugadores). Cada cliente
    // sobrescribe su propio nodo con `updatePlayerState` durante la partida.
    final playersMap = players.map((uid, name) => MapEntry(uid, {
          'displayName': name,
        }));

    // Campos del modo basta (opcionales para duel/sprint). La letra arranca
    // vacía: la ruleta la fija después vía `setBastaLetter`. Los mapas vacíos
    // no se escriben porque Firebase RTDB no admite colecciones vacías.
    // La cantidad de rondas vive en `totalRounds`: el campo `rounds` del match
    // ya es la lista de rondas de traducción del modo duelo. La máquina de
    // rondas arranca en la fase 'letter' de la ronda 1 (el host la lanza).
    final bastaFields = mode == GameMode.basta
        ? <String, Object?>{
            'letter': letter ?? '',
            'currentRound': 1,
            'roundPhase': 'letter',
            if (categories != null && categories.isNotEmpty)
              'categories': categories,
            if (answers != null && answers.isNotEmpty) 'answers': answers,
            if (vetoes != null && vetoes.isNotEmpty) 'vetoes': vetoes,
            'totalRounds': rounds ?? 5,
          }
        : null;

    // Cada modo persiste SÓLO la pareja de campos de su variante sellada
    // (SRP/ISP): sprint -> wordList/text; duelo -> dictDirection/rounds;
    // basta -> letter/answers/vetoes/categories/totalRounds.
    await matchRef.set({
      'matchId': matchId,
      'hostId': hostId,
      'mode': mode.name,
      'status': 'countdown',
      'durationSeconds': durationSeconds,
      'players': playersMap,
      if (mode == GameMode.sprint) ...{
        'wordList': wordList,
        'text': '',
      },
      if (mode == GameMode.duel) ...{
        'dictDirection': direction?.key ?? 'es-en',
        'rounds': translationRounds?.map((r) => r.toJson()).toList(),
      },
      ...?bastaFields,
    });
    return matchId;
  }

  /// Genera las rondas de traducción de la partida (mismo set para ambos
  /// jugadores). Vacío/null si el diccionario no tiene preguntas.
  Future<List<TranslationRound>> _buildRounds(
    TranslationDirection direction, {
    String? category,
    required int count,
  }) async {
    final questions = await _dict.randomQuestions(
      direction,
      category: (category == null || category.isEmpty) ? null : category,
      count: count,
    );
    // Mapeo compartido con el modo práctica (ver practice_launcher.dart).
    return toTranslationRounds(questions);
  }

  @override
  Future<void> linkMatchId(String roomId, String matchId) async {
    // La sala deja de "esperar": cancela la guardia onDisconnect para que una
    // desconexión posterior del host NO borre la sala de referencia
    // (status 'closed' + matchId) a mitad de partida.
    try {
      await _rooms.child(roomId).onDisconnect().cancel();
    } catch (_) {
      // Best-effort: si cancelar falla (p. ej. sin red), la sala podría
      // borrarse al desconectarse el host; el match sigue vivo en
      // activeMatches y los invitados ya navegaron vía matchId.
    }
    await _rooms.child(roomId).update({
      'matchId': matchId,
      'status': 'closed',
    });
  }

  @override
  Stream<Match?> watchMatch(String matchId) {
    return _activeMatches(matchId).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return null;
      return Match.fromJson(_deepStringMap(value)).copyWith(matchId: matchId);
    });
  }

  /// Firebase Realtime DB devuelve `Map<dynamic, dynamic>`; convierte el árbol
  /// completo a `Map<String, dynamic>` para que freezed lo deserialice bien.
  ///
  /// También recorre los elementos de las listas (p. ej. las `rounds` del
  /// duelo), que llegan como `Map<Object?, Object?>` y necesitan convertirse a
  /// `Map<String, dynamic>` antes de pasarlos a `TranslationRound.fromJson`.
  static Map<String, dynamic> _deepStringMap(Map<dynamic, dynamic> map) {
    return map.map((k, v) {
      final key = k as String;
      if (v is Map) {
        return MapEntry(key, _deepStringMap(v));
      }
      if (v is List) {
        return MapEntry(
          key,
          v.map((e) => e is Map ? _deepStringMap(e) : e).toList(),
        );
      }
      return MapEntry(key, v);
    });
  }

  @override
  Future<void> startMatch(String matchId, int durationSeconds) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchHost(match, uid)) return;
    final matchRef = _activeMatches(matchId);
    await matchRef.update({
      'status': 'playing',
      'durationSeconds': durationSeconds,
      'startTimestamp': ServerValue.timestamp,
    });
    // Camino A en el match: guardia onDisconnect del HOST. Solo el host llama
    // a startMatch. Si su conexión cae a mitad de partida, el servidor escribe
    // `hostDisconnectedAt` (timestamp de servidor) en el nodo del match y los
    // invitados lo detectan vía `watchMatch` para avisar "HOST SE DESCONECTÓ".
    await _registerHostDisconnectGuard(matchRef);
  }

  /// Guardia de desconexión del host durante la partida (Camino A en el
  /// match). Al caer la conexión del HOST, el servidor escribe
  /// `hostDisconnectedAt` en el nodo del match; los demás jugadores lo ven y
  /// muestran el aviso de host desconectado. Best-effort: si el registro falla
  /// (red inestable justo al arrancar), la partida sigue sin aviso.
  static Future<void> _registerHostDisconnectGuard(
    DatabaseReference matchRef,
  ) async {
    try {
      await matchRef.onDisconnect().update({
        'hostDisconnectedAt': ServerValue.timestamp,
      });
    } catch (_) {
      // Best-effort.
    }
  }

  /// Cancela la guardia onDisconnect del host sobre el match (al terminar la
  /// partida o abandonarla): evita que una desconexión posterior escriba
  /// `hostDisconnectedAt` en un match ya finalizado. No-op si esta conexión no
  /// registró guardia (p. ej. la llamó un invitado).
  static Future<void> _cancelHostDisconnectGuard(
    DatabaseReference matchRef,
  ) async {
    try {
      await matchRef.onDisconnect().cancel();
    } catch (_) {
      // Best-effort.
    }
  }

  /// Registra la respuesta de basta de un jugador:
  /// `answers/{userId}/{category} = word`.
  @override
  Future<void> submitAnswer(
    String matchId, {
    required String userId,
    required String category,
    required String word,
  }) {
    return _activeMatches(
      matchId,
    ).child('answers').child(userId).child(category).set(word);
  }

  /// Fija la letra de la ronda actual de basta Y arranca la fase de juego:
  /// escribe `letter` + `roundPhase='playing'` + `roundStartAt` en el nodo.
  @override
  Future<void> setBastaLetter(
    String matchId,
    String letter, {
    required int roundStartAt,
  }) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchHost(match, uid)) return;
    return _activeMatches(matchId).update({
      'letter': letter,
      'roundPhase': 'playing',
      'roundStartAt': roundStartAt,
    });
  }

  /// Publica la semilla + el instante de arranque (tiempo de servidor) de la
  /// ruleta antes de fijar la letra. No toca `roundPhase`.
  @override
  Future<void> setBastaLetterSeed(
    String matchId,
    int seed, {
    required int startAt,
  }) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchHost(match, uid)) return;
    return _activeMatches(matchId).update({
      'letterSeed': seed,
      'spinStartAt': startAt,
    });
  }

  /// Hora actual en tiempo de SERVIDOR usando el offset que Firebase calcula
  /// entre el reloj local y el del servidor (`/.info/serverTimeOffset`).
  ///
  /// El offset se consulta UNA vez y se cachea ([_serverOffset]): así, en el
  /// instante de arrancar la ruleta esta llamada no toca la red y no puede
  /// retrasar la animación en el no-host. El prewarm se hace en el arranque de
  /// la partida (ver [prewarmServerTime]).
  @override
  Future<int> serverTimeMillis() async {
    final offset = _serverOffset ??= await _loadServerOffset();
    return DateTime.now().millisecondsSinceEpoch + offset;
  }

  /// Calcula y cachea el offset servidor-reloj local (no-op si ya está).
  @override
  Future<void> prewarmServerTime() async {
    _serverOffset ??= await _loadServerOffset();
  }

  /// Ver doc en [MatchRepository.correctedNowMillis].
  @override
  int correctedNowMillis() =>
      DateTime.now().millisecondsSinceEpoch + (_serverOffset ?? 0);

  Future<int> _loadServerOffset() async {
    try {
      // `.info/serverTimeOffset` es un nodo sintético que resuelve el propio
      // SDK cliente (nunca existe en el servidor real): `.get()` fuerza una
      // consulta al servidor y este la rechaza con "Invalid token in path".
      // `.once()` sí respeta el manejo local especial de `.info/*`.
      final snap = await _db.ref('.info/serverTimeOffset').once();
      final value = (snap.snapshot.value as num?)?.toInt() ?? 0;
      // ignore: avoid_print
      print('[SYNC-DEBUG] _loadServerOffset OK -> $value ms');
      return value;
    } catch (e) {
      // Sin red todavía: se usa el reloj local como aproximación.
      // ignore: avoid_print
      print('[SYNC-DEBUG] _loadServerOffset FALLÓ -> offset=0 ($e)');
      return 0;
    }
  }

  /// Escribe la fase COMPARTIDA de la ronda (`roundPhase`) en el nodo del
  /// match: 'correcting' (fin GLOBAL de ronda, reloj único) o 'results'
  /// (host cierra la corrección).
  @override
  Future<void> setBastaPhase(String matchId, String roundPhase) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null) return;
    final allowed = _isMatchHost(match, uid) ||
        (roundPhase == 'correcting' && _isMatchMember(match, uid));
    if (!allowed) return;
    return _activeMatches(matchId).child('roundPhase').set(roundPhase);
  }

  /// Persiste el mapa COMPLETO de puntos ACUMULADOS por jugador (`scores`).
  /// Autoritativo: solo el host lo escribe al cerrar cada corrección.
  @override
  Future<void> commitBastaScores(
    String matchId, {
    required Map<String, int> scores,
  }) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchHost(match, uid)) return;
    return _activeMatches(matchId).child('scores').set(scores);
  }

  /// El host avanza a la siguiente ronda: escribe `currentRound`,
  /// `roundPhase='letter'` y `letter=''`, y borra el round-local de la ronda
  /// anterior (`answers`, `vetoes`, `corrected` y `ready`, con `null` en el
  /// update multi-path).
  @override
  Future<void> nextBastaRound(
    String matchId, {
    required int currentRound,
  }) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchHost(match, uid)) return;
    return _activeMatches(matchId).update({
      'currentRound': currentRound,
      'roundPhase': 'letter',
      'letter': '',
      'letterSeed': 0,
      'spinStartAt': 0,
      'answers': null,
      'vetoes': null,
      'corrected': null,
      'ready': null,
    });
  }

  /// Marca que el jugador [userId] terminó su corrección: `corrected/{uid}`.
  /// Lo escribe cada jugador al terminar de vetar (pasa a su podio solo).
  @override
  Future<void> setBastaCorrected(
    String matchId, {
    required String userId,
  }) {
    return _activeMatches(matchId).child('corrected').child(userId).set(true);
  }

  /// Marca "Listo" a [userId] en el podio: `ready/{uid} = true`.
  @override
  Future<void> setBastaReady(
    String matchId, {
    required String userId,
  }) {
    return _activeMatches(matchId).child('ready').child(userId).set(true);
  }

  /// Cierra la PARTIDA completa de basta (última ronda): resultados finales,
  /// `status='finished'` y ganador.
  ///
  /// No se borra la sala: queda `status='closed'` con su `matchId` como
  /// referencia para una futura reconexión. [cleanupStaleRooms] la purga
  /// (salas con match) a partir de los 5 min, evitando salas huérfanas aunque
  /// el host se desconecte.
  @override
  Future<void> finishBastaMatch(
    String matchId, {
    String? roomId,
    required String? winnerId,
    required Map<String, int> finalScores,
  }) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchHost(match, uid)) return;
    final matchRef = _activeMatches(matchId);
    // Ya no interesa detectar la desconexión del host: la partida terminó.
    await _cancelHostDisconnectGuard(matchRef);
    await matchRef.update({
      'roundPhase': 'results',
      'scores': finalScores,
      'status': 'finished',
      'winnerId': winnerId,
      'finishedAt': ServerValue.timestamp,
    });
  }

  /// Registra un veto de basta: [targetUserId] impugna la palabra [word] que
  /// escribió [ownerId] en [category]. Estructura:
  /// `vetoes/{ownerId}/{category}/{word}/{targetUserId} = true`.
  @override
  Future<void> vetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  }) {
    return _activeMatches(matchId)
        .child('vetoes')
        .child(ownerId)
        .child(category)
        .child(word)
        .child(targetUserId)
        .set(true);
  }

  /// Quita el veto de [targetUserId] sobre la palabra de [ownerId]: elimina el
  /// nodo `vetoes/{ownerId}/{category}/{word}/{targetUserId}`.
  @override
  Future<void> unvetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  }) {
    return _activeMatches(matchId)
        .child('vetoes')
        .child(ownerId)
        .child(category)
        .child(word)
        .child(targetUserId)
        .remove();
  }

  @override
  Future<void> updatePlayerState(
    String matchId, {
    required String userId,
    required MatchSnapshot snapshot,
  }) {
    return _activeMatches(
      matchId,
    ).child('players').child(userId).update(snapshot.toJson());
  }

  @override
  Future<void> finishMatch(String matchId, {String? roomId}) async {
    final uid = _auth.currentUser?.uid;
    final match = await _readMatch(matchId);
    if (uid == null || match == null || !_isMatchMember(match, uid)) return;
    final matchRef = _activeMatches(matchId);
    // La partida terminó: ya no se detecta la desconexión del host.
    await _cancelHostDisconnectGuard(matchRef);
    // La sala queda `status='closed'` con su `matchId` (no se borra) como
    // referencia para una futura reconexión; `cleanupStaleRooms` la purga.
    await matchRef.update({
      'status': 'finished',
      'finishedAt': ServerValue.timestamp,
    });
  }

  /// Determina el ganador de forma autoritativa mediante una transacción.
  ///
  /// Lee el estado de ambos jugadores y decide:
  ///  - Duel: gana quien haya completado la frase antes
  ///    (menor `finishTimestamp`). Si nadie ha terminado aún, no resuelve.
  ///  - Sprint: gana quien tenga más palabras (`score`); desempate por WPM.
  ///    Solo resuelve cuando ambos jugadores reportaron `finished: true`.
  ///
  /// Solo escribe `winnerId` si aún no está asignado, por lo que clientes
  /// manipuladores no pueden sobrescribir el resultado.
  @override
  Future<String?> resolveWinner(
    String matchId, {
    required String userId,
    required GameMode mode,
  }) async {
    // Sin transacción en el nivel del match: la regla `.write` de
    // `activeMatches/{matchId}` solo permite CREAR. Se lee, se calcula y se
    // escribe `winnerId` con transacción en el nodo hijo (el primero gana).
    final ref = _activeMatches(matchId);
    final snap = await ref.once();
    final data = snap.snapshot.value;
    if (data is! Map) return null;
    if (data['winnerId'] != null) return data['winnerId'] as String?;

    final players = data['players'];
    if (players is! Map || players.isEmpty) return null;

    final started = (data['startTimestamp'] as num?)?.toInt() ?? 0;
    final duration = (data['durationSeconds'] as num?)?.toInt() ?? 0;
    const graceMs = 5000;
    final allowPartial = started > 0 &&
        DateTime.now().millisecondsSinceEpoch > started + duration * 1000 + graceMs;

    final outcome = computeWinner(
      players,
      mode,
      allowUnfinished: allowPartial,
    );
    if (!outcome.resolved) {
      final current = await ref.child('winnerId').once();
      return current.snapshot.value as String?;
    }

    if (outcome.winnerId != null) {
      try {
        final claimed = await ref.child('winnerId').runTransaction((current) {
          if (current != null) return Transaction.abort();
          return Transaction.success(outcome.winnerId);
        });
        if (!claimed.committed) {
          final current = await ref.child('winnerId').once();
          return current.snapshot.value as String?;
        }
      } catch (_) {
        final current = await ref.child('winnerId').once();
        return current.snapshot.value as String?;
      }
    }
    // `winnerId` queda en null cuando es empate; `status='finished'` lo sella
    // (las reglas permiten a cualquier miembro cerrar con 'finished').
    // Sin pertenencia no se intenta: sería denegado (`Permission denied`).
    final closerUid = _auth.currentUser?.uid;
    final closerData = Map<String, dynamic>.from(data);
    if (closerUid != null && _isMatchMember(closerData, closerUid)) {
      try {
        await ref.update({'status': 'finished'});
      } catch (_) {
        // El rival ya lo cerró: el veredicto vale igual.
      }
    }
    return outcome.winnerId;
  }

  @override
  Future<void> leaveRoom(String roomId) async {
    // Solo el host puede borrar la sala entera (reglas `rooms/{roomId}`);
    // el invitado solo retira su propio nodo `players/{uid}`. Intentar
    // borrar una sala ajena es denegado (`Permission denied`).
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      final snap = await _rooms.child(roomId).once();
      final data = snap.snapshot.value;
      if (data is! Map) return;
      if (data['host'] == uid) {
        await _rooms.child(roomId).remove();
      } else {
        await _rooms.child(roomId).child('players').child(uid).remove();
      }
    } catch (_) {}
  }

  /// Variante pública de [_randomRoomCode] para reutilizarla desde
  /// [FirebaseRoomRepository] sin duplicar la lógica.
  static String randomRoomCode() => _randomRoomCode();

  /// Variante pública de [_deepStringMap] para reutilizarla desde
  /// [FirebaseRoomRepository] sin duplicar la lógica.
  static Map<String, dynamic> deepStringMap(Map<dynamic, dynamic> map) =>
      _deepStringMap(map);

  /// Decide el ganador de forma autoritativa a partir del estado crudo de
  /// los jugadores (`activeMatches/{matchId}/players`).
  ///
  ///  - Duel (traducción): gana quien más rondas haya acertado (`score`);
  ///    con `score` igual, gana quien menos palabras haya cambiado (`skips`,
  ///    menos es mejor) y, si aún así empatan, mayor WPM. Solo resuelve
  ///    cuando ambos reportaron `finished: true` (el temporizador llegó a su
  ///    fin).
  ///  - Sprint: gana quien tenga más `score` en la partida aún terminada
  ///    (ambos `finished: true`), con WPM de desempate.
  ///
  /// Con N jugadores, si [allowUnfinished] es `true` se resuelve aunque no
  /// todos hayan reportado `finished` (p. ej. alguien se desconectó): los
  /// ausentes cuentan como cero/últimos y se evita la partida congelada.
  ///
  /// `resolved: false` mientras no sea determinable todavía (no todos
  /// terminaron). `resolved: true` con `winnerId: null` significa que la
  /// partida ya se puede cerrar pero terminó en empate (todos los criterios
  /// de desempate agotados y el primer puesto sigue igualado).
  static ({bool resolved, String? winnerId}) computeWinner(
    Map<Object?, Object?> players,
    GameMode mode, {
    bool allowUnfinished = false,
  }) {
    if (players.isEmpty) return (resolved: false, winnerId: null);

    final allFinished =
        players.entries.every((e) => (e.value as Map)['finished'] == true);
    if (!allFinished && !allowUnfinished) {
      return (resolved: false, winnerId: null);
    }

    final comparator = mode == GameMode.duel
        ? (MapEntry<Object?, Object?> a, MapEntry<Object?, Object?> b) {
            // Duelo de traducción: por rondas acertadas (score); a score
            // igual, menos cambios de palabra gana; si aún así empatan, WPM.
            final aScore = (a.value as Map)['score'] as num? ?? 0;
            final bScore = (b.value as Map)['score'] as num? ?? 0;
            if (aScore != bScore) return bScore.compareTo(aScore);
            final aSkips = (a.value as Map)['skips'] as num? ?? 0;
            final bSkips = (b.value as Map)['skips'] as num? ?? 0;
            if (aSkips != bSkips) return aSkips.compareTo(bSkips);
            final aWpm = (a.value as Map)['wpm'] as num? ?? 0;
            final bWpm = (b.value as Map)['wpm'] as num? ?? 0;
            return bWpm.compareTo(aWpm);
          }
        : (MapEntry<Object?, Object?> a, MapEntry<Object?, Object?> b) {
            final aScore = (a.value as Map)['score'] as num? ?? 0;
            final bScore = (b.value as Map)['score'] as num? ?? 0;
            if (aScore != bScore) return bScore.compareTo(aScore);
            final aWpm = (a.value as Map)['wpm'] as num? ?? 0;
            final bWpm = (b.value as Map)['wpm'] as num? ?? 0;
            return bWpm.compareTo(aWpm);
          };

    final rank = rankWithTiebreak(players.entries.toList(), comparator);
    return (
      resolved: true,
      winnerId: rank.isDraw ? null : rank.ranked.first.key as String,
    );
  }
}
