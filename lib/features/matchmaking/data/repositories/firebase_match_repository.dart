import 'dart:async';
import 'dart:math';

import 'package:firebase_database/firebase_database.dart';

import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/utils/word_bank.dart';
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
  })  : _db = database ?? FirebaseDatabase.instance,
        _words = wordBank ?? WordBank(),
        _dict = dictionary ?? TranslationDictionary();

  final FirebaseDatabase _db;
  final WordBank _words;
  final TranslationDictionary _dict;

  DatabaseReference get _rooms => _db.ref('rooms');
  DatabaseReference _activeMatches([String? id]) =>
      _db.ref('activeMatches/${id ?? ''}');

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
          data['guest'] == null &&
          data['matchId'] == null &&
          now - createdAt < 60000) {
        return entry.key as String;
      }
    }
    return null;
  }

  /// Elimina basura acumulada de forma conservadora para no romper el flujo:
  /// - Salas abandonadas (>60s) que aún no tienen invitado (nadie está
  ///   emparejándose sobre ellas).
  /// - Salas que ya tienen `matchId` (partida creada) y llevan más de 5 min
  ///   (ya jugadas / huérfanas).
  /// No borra salas con `guest` asignado (en pleno proceso de emparejado),
  /// ni partidas activas (status != 'finished').
  @override
  Future<void> cleanupStaleRooms() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // 1) Limpieza de salas: solo huérfanas o partidas antiguas ya cerradas.
    final roomsSnap = await _rooms.once().timeout(const Duration(seconds: 8));
    final rooms = roomsSnap.snapshot.value;
    if (rooms is Map) {
      for (final entry in rooms.entries) {
        final data = Map<String, dynamic>.from(entry.value as Map);
        final createdAt = (data['createdAt'] as num?)?.toInt() ?? 0;
        final hasGuest = data['guest'] != null;
        final hasMatch = data['matchId'] != null;
        final abandoned = !hasGuest && !hasMatch && now - createdAt > 60000;
        final orphanedMatch = hasMatch && now - createdAt > 300000;
        if (abandoned || orphanedMatch) {
          await _rooms.child(entry.key as String).remove();
        }
      }
    }

    // 2) Limpieza de partidas: solo las ya finalizadas hace más de 5 min.
    final matchesSnap = await _db
        .ref('activeMatches')
        .once()
        .timeout(const Duration(seconds: 8));
    final matches = matchesSnap.snapshot.value;
    if (matches is Map) {
      for (final entry in matches.entries) {
        final data = Map<String, dynamic>.from(entry.value as Map);
        final status = data['status'] as String?;
        final finishedAt = (data['finishedAt'] as num?)?.toInt() ?? 0;
        if (status == 'finished' && now - finishedAt > 300000) {
          await _db.ref('activeMatches/${entry.key}').remove();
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
    return roomRef.key!;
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
      // Solo se unen a una sala abierta, sin invitado y sin partida enlazada.
      if (data['status'] == 'closed' ||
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
  }) async {
    final matchRef = _activeMatches().push();
    final matchId = matchRef.key!;

    // Palabras/frases/rondas obtenidas del diccionario empaquetado.
    final wordList = mode == GameMode.sprint ? await _words.randomWords(40) : null;
    final rounds = mode == GameMode.duel
        ? await _buildRounds(
            direction ?? TranslationDirection.esToEn,
            category: category,
            count: roundCount ?? 24,
          )
        : null;

    // Siembra a TODOS los participantes (1v1 o N jugadores). Cada cliente
    // sobrescribe su propio nodo con `updatePlayerState` durante la partida.
    final playersMap = players.map((uid, name) => MapEntry(uid, {
          'displayName': name,
        }));

    await matchRef.set({
      'matchId': matchId,
      'hostId': hostId,
      'mode': mode.name,
      'status': 'countdown',
      'durationSeconds': durationSeconds,
      'wordList': wordList,
      'dictDirection': direction?.key ?? 'es-en',
      'rounds': rounds?.map((r) => r.toJson()).toList(),
      'players': playersMap,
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
    return questions
        .map(
          (q) => TranslationRound(
            prompt: q.prompt,
            answers: q.answers,
            category: q.category,
          ),
        )
        .toList();
  }

  @override
  Future<void> linkMatchId(String roomId, String matchId) {
    return _rooms.child(roomId).update({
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
    await _activeMatches(matchId).update({
      'status': 'playing',
      'durationSeconds': durationSeconds,
      'startTimestamp': ServerValue.timestamp,
    });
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
    await _activeMatches(
      matchId,
    ).update({'status': 'finished', 'finishedAt': ServerValue.timestamp});
    if (roomId != null) await _rooms.child(roomId).remove();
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
    final ref = _activeMatches(matchId);
    final outcome = await ref.runTransaction((data) {
      if (data is! Map) return Transaction.abort();
      if (data['winnerId'] != null) {
        return Transaction.abort();
      }

      final players = data['players'];
      if (players is! Map || players.isEmpty) return Transaction.abort();

      // Decisión autoritativa del ganador a partir del estado de la partida.
      // Con N jugadores, si alguien se desconecta y nunca reporta `finished`,
      // se resuelve igualmente cuando haya pasado el tiempo de partida + margen
      // (`allowUnfinished`): evita congelar la partida sin ganador.
      final started = (data['startTimestamp'] as num?)?.toInt() ?? 0;
      final duration = (data['durationSeconds'] as num?)?.toInt() ?? 0;
      const graceMs = 5000;
      final allowPartial = started > 0 &&
          DateTime.now().millisecondsSinceEpoch > started + duration * 1000 + graceMs;

      final winner = computeWinner(
        players,
        mode,
        allowUnfinished: allowPartial,
      );
      if (winner == null) return Transaction.abort();

      data['winnerId'] = winner;
      data['status'] = 'finished';
      return Transaction.success(data);
    });

    if (!outcome.committed) {
      // Releer el winnerId actual (puede haberlo puesto el rival).
      final snap = await ref.child('winnerId').once();
      return snap.snapshot.value as String?;
    }
    return outcome.snapshot.child('winnerId').value as String?;
  }

  @override
  Future<void> leaveRoom(String roomId) async {
    await _rooms.child(roomId).remove();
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
  /// Devuelve el `userId` ganador o `null` si aún no es determinable.
  static String? computeWinner(
    Map<Object?, Object?> players,
    GameMode mode, {
    bool allowUnfinished = false,
  }) {
    if (players.isEmpty) return null;

    final allFinished =
        players.entries.every((e) => (e.value as Map)['finished'] == true);
    if (!allFinished && !allowUnfinished) return null;

    final sorted = players.entries.toList();
    if (mode == GameMode.duel) {
      // Duelo de traducción: por rondas acertadas (score) al acabar el tiempo.
      sorted.sort((a, b) {
        final aScore = (a.value as Map)['score'] as num? ?? 0;
        final bScore = (b.value as Map)['score'] as num? ?? 0;
        if (aScore != bScore) return bScore.compareTo(aScore);
        // Desempate: menos cambios de palabra gana.
        final aSkips = (a.value as Map)['skips'] as num? ?? 0;
        final bSkips = (b.value as Map)['skips'] as num? ?? 0;
        if (aSkips != bSkips) return aSkips.compareTo(bSkips);
        final aWpm = (a.value as Map)['wpm'] as num? ?? 0;
        final bWpm = (b.value as Map)['wpm'] as num? ?? 0;
        return bWpm.compareTo(aWpm);
      });
      return sorted.first.key as String;
    }

    sorted.sort((a, b) {
      final aScore = (a.value as Map)['score'] as num? ?? 0;
      final bScore = (b.value as Map)['score'] as num? ?? 0;
      if (aScore != bScore) return bScore.compareTo(aScore);
      final aWpm = (a.value as Map)['wpm'] as num? ?? 0;
      final bWpm = (b.value as Map)['wpm'] as num? ?? 0;
      return bWpm.compareTo(aWpm);
    });
    return sorted.first.key as String;
  }
}
