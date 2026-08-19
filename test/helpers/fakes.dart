import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/core/audio/tick_player.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/history/domain/entities/match_record.dart';
import 'package:type_fast/features/history/domain/repositories/history_repository.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room_player.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room_visibility.dart';
import 'package:type_fast/features/matchmaking/domain/entities/translation_round.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/match_repository.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/room_repository.dart';

/// Tick de ruleta NO-op para tests (sin plataforma de audio en flutter_test).
class FakeTickPlayer extends TickPlayer {
  int playCount = 0;

  @override
  void play() {
    playCount++;
  }
}

/// Repositorio en memoria para tests. Graba las actualizaciones de estado
/// y las asignaciones de ganador, y deja configurable el comportamiento de
/// matchmaking.
/// Repositorio con reloj de SERVIDOR controlable (determinista para tests de
/// la ruleta): [serverTimeMillis] devuelve el valor fijado en [serverTime],
/// NO `DateTime.now()`, para que el delay de arranque del giro sea exacto y no
/// dependa del tiempo real que tarde la máquina en ejecutar el test.
class FixedClockMatchRepository extends FakeMatchRepository {
  FixedClockMatchRepository({this.serverTime = 0});

  int serverTime;

  @override
  Future<int> serverTimeMillis() async => serverTime;
}

class FakeMatchRepository implements MatchRepository {
  FakeMatchRepository();
  final List<MatchSnapshot> updateCalls = [];
  MatchSnapshot? lastUpdate;
  String? lastMatchId;
  String? lastUserId;

  final List<String> winnerResolutions = [];

  /// Ids de [finishMatch] invocados (para verificar que la práctica NO cierra
  /// ninguna partida/sala en red). Retrocompatible: default vacío.
  final List<String> finishMatchCalls = [];

  /// habitaciones de espera disponibles (ids) para [findWaitingRoom].
  List<String?> waitingRooms = [null];
  bool joinResult = true;
  String? matchIdForRoom = 'match-test';
  bool rivalJoined = true;
  RoomGuest guest = const RoomGuest(id: 'guest1', displayName: 'Rival');

  @override
  Future<String?> findWaitingRoom(GameMode mode) async {
    if (waitingRooms.isEmpty) return null;
    return waitingRooms.removeAt(0);
  }

  @override
  Future<void> cleanupStaleRooms() async {}

  @override
  Future<String> createRoom({
    required String userId,
    required String displayName,
    required GameMode mode,
  }) async =>
      'room-host';

  @override
  Future<bool> joinRoom({
    required String roomId,
    required String userId,
    required String displayName,
  }) async =>
      joinResult;

  @override
  Future<String?> waitForMatchId(String roomId) async => matchIdForRoom;

  @override
  Future<RoomGuest> getRoomGuest(String roomId) async => guest;

  @override
  Future<String> getRoomCode(String roomId) async => 'K3QZ';

  @override
  Future<bool> waitForRival(
    String roomId, {
    Duration timeout = const Duration(seconds: 45),
  }) async =>
      rivalJoined;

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
  }) async =>
      'match-x';

  @override
  Future<void> linkMatchId(String roomId, String matchId) async {}

  @override
  Stream<Match?> watchMatch(String matchId) => Stream.value(null);

  @override
  Future<void> startMatch(String matchId, int durationSeconds) async {}

  @override
  Future<void> submitAnswer(
    String matchId, {
    required String userId,
    required String category,
    required String word,
  }) async {}

  @override
  Future<void> setBastaLetter(String matchId, String letter) async {}

  @override
  Future<void> setBastaLetterSeed(
    String matchId,
    int seed, {
    required int startAt,
  }) async {}

  @override
  Future<int> serverTimeMillis() async =>
      DateTime.now().millisecondsSinceEpoch;

  @override
  Future<void> prewarmServerTime() async {}

  @override
  Future<void> setBastaPhase(String matchId, String roundPhase) async {}

  @override
  Future<void> vetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  }) async {}

  @override
  Future<void> unvetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  }) async {}

  @override
  Future<void> commitBastaScores(
    String matchId, {
    required Map<String, int> scores,
  }) async {}

  @override
  Future<void> nextBastaRound(
    String matchId, {
    required int currentRound,
  }) async {}

  @override
  Future<void> setBastaCorrected(
    String matchId, {
    required String userId,
  }) async {}

  @override
  Future<void> setBastaReady(
    String matchId, {
    required String userId,
  }) async {}

  @override
  Future<void> finishBastaMatch(
    String matchId, {
    String? roomId,
    required String winnerId,
    required Map<String, int> finalScores,
  }) async {}

  @override
  Future<void> updatePlayerState(
    String matchId, {
    required String userId,
    required MatchSnapshot snapshot,
  }) async {
    lastMatchId = matchId;
    lastUserId = userId;
    lastUpdate = snapshot;
    updateCalls.add(snapshot);
  }

  @override
  Future<String?> resolveWinner(
    String matchId, {
    required String userId,
    required GameMode mode,
  }) async {
    winnerResolutions.add(userId);
    return winnerResolutions.last;
  }

  @override
  Future<void> finishMatch(String matchId, {String? roomId}) async {
    finishMatchCalls.add(matchId);
  }

  @override
  Future<void> leaveRoom(String roomId) async {}
}

/// Repositorio de salas en memoria para tests.
///
/// Permite construir `roomControllerProvider` sin tocar Firebase. `activeMatchProvider`
/// y la limpieza de sala de sprint/duel (`_roomIdToClose`) leen
/// `roomControllerProvider`; sin este override, el `FirebaseRoomRepository` real
/// llamaría a `Firebase.app()` y lanzaría en el entorno de test.
class FakeRoomRepository implements RoomRepository {
  FakeRoomRepository();

  /// Sala "en curso" que devuelven las lecturas; `null` por defecto (idle).
  Room? currentRoom;

  /// Sala que devuelve [createRoom] cuando se fija; si es `null` se construye
  /// una por defecto a partir de los parámetros recibidos (host listo).
  Room? roomToCreate;

  /// Si `true`, [joinRoomByCode] devuelve `null` (código inválido, sala
  /// cerrada o llena, o sala privada sin el código correcto).
  bool returnNullOnJoinByCode = false;

  /// Si `true`, [joinRoom] devuelve `null` (sala llena/cerrada o el modo no
  /// coincide con el de la sala: regresión del bug de "Ideas Robert.md").
  bool returnNullOnJoin = false;

  /// Resultado de [startMatch]; `null` simula que la transacción rechaza el
  /// arranque. Configúralo a un id para que el host llegue a `starting`.
  String? startMatchResult;

  /// Salas públicas que devuelve [watchPublicRooms] por modo (todas, sin
  /// filtrar: el test controla qué incluye).
  List<Room> publicRooms = const [];

  // --- Llamadas registradas para verificar interacciones ---

  final List<Map<String, Object?>> createRoomCalls = [];
  final List<Map<String, Object?>> joinByCodeCalls = [];
  final List<Map<String, Object?>> joinRoomCalls = [];
  final List<({String roomId, String uid, bool ready})> setReadyCalls = [];
  final List<String> startMatchCalls = [];
  final List<Map<String, Object?>> updateSettingsCalls = [];
  final List<({String roomId, String uid})> leaveRoomCalls = [];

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
    createRoomCalls.add({
      'hostId': hostId,
      'hostName': hostName,
      'avatarId': avatarId,
      'mode': mode,
      'maxPlayers': maxPlayers,
      'timerSeconds': timerSeconds,
      'visibility': visibility,
      'dictDirection': dictDirection,
      'category': category,
      'rounds': rounds,
      'categories': categories,
    });
    final room = roomToCreate ??
        currentRoom ??
        Room(
          id: 'room-1',
          hostId: hostId,
          hostName: hostName,
          mode: mode,
          code: 'ABCD',
          visibility: visibility,
          maxPlayers: maxPlayers,
          timerSeconds: timerSeconds,
          dictDirection: dictDirection ?? 'es-en',
          category: category ?? '',
          createdAt: 1,
          players: {
            hostId: RoomPlayer(
              uid: hostId,
              displayName: hostName,
              avatarId: avatarId,
              isHost: true,
              ready: true,
              joinedAt: 1,
            ),
          },
        );
    currentRoom = room;
    return room;
  }

  @override
  Future<Room?> joinRoomByCode({
    required String code,
    required String uid,
    required String displayName,
    required String avatarId,
    GameMode? mode,
  }) async {
    joinByCodeCalls.add({
      'code': code,
      'uid': uid,
      'displayName': displayName,
      'avatarId': avatarId,
      'mode': mode,
    });
    if (returnNullOnJoinByCode) return null;
    return currentRoom;
  }

  @override
  Future<Room?> joinRoom({
    required String roomId,
    required String uid,
    required String displayName,
    required String avatarId,
    required GameMode mode,
  }) async {
    joinRoomCalls.add({
      'roomId': roomId,
      'uid': uid,
      'displayName': displayName,
      'avatarId': avatarId,
      'mode': mode,
    });
    if (returnNullOnJoin) return null;
    return currentRoom;
  }

  @override
  Stream<Room?> watchRoom(String roomId) => Stream.value(currentRoom);

  @override
  Stream<List<Room>> watchPublicRooms(GameMode mode) =>
      Stream.value(publicRooms);

  @override
  Future<void> setReady(String roomId, String uid, bool ready) async {
    setReadyCalls.add((roomId: roomId, uid: uid, ready: ready));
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
    updateSettingsCalls.add({
      'roomId': roomId,
      'maxPlayers': maxPlayers,
      'timerSeconds': timerSeconds,
      'visibility': visibility,
      'dictDirection': dictDirection,
      'category': category,
      'rounds': rounds,
      'categories': categories,
    });
  }

  @override
  Future<String?> startMatch(String roomId) async {
    startMatchCalls.add(roomId);
    return startMatchResult;
  }

  @override
  Future<void> leaveRoom(String roomId, String uid) async {
    leaveRoomCalls.add((roomId: roomId, uid: uid));
  }
}

/// Construye un [ProviderContainer] con el usuario y los repositorios
/// sobreescritos (sin uso real de Firebase ni Hive).
ProviderContainer makeContainer(FakeMatchRepository repo, {String userId = 'u1'}) {
  return ProviderContainer(
    overrides: [
      currentUserProvider.overrideWith(
        (ref) => Stream.value(
          UserProfile(id: userId, displayName: 'Ana'),
        ),
      ),
      matchRepositoryProvider.overrideWithValue(repo),
      roomRepositoryProvider.overrideWithValue(FakeRoomRepository()),
    ],
  );
}

/// Repositorio de historial en memoria para tests. Cuenta las escrituras para
/// verificar que la práctica NO guarda en el historial personal.
class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository();

  final List<MatchRecord> added = [];

  int get addCalls => added.length;

  @override
  Future<void> add(MatchRecord record) async => added.add(record);

  @override
  Future<List<MatchRecord>> getRecent({int limit = 50}) async =>
      added.reversed.take(limit).toList();
}

/// Construye un [ProviderContainer] para probar `RoomController`, usando el
/// [FakeRoomRepository] concreto (ya configurado) y el usuario autenticado.
///
/// No sobreescribe `matchRepositoryProvider`: el flujo de salas no lo toca y,
/// si un test lo necesitara, puede añadir su propio override encima.
ProviderContainer makeRoomContainer(
  FakeRoomRepository roomRepo, {
  String userId = 'u1',
}) {
  return ProviderContainer(
    overrides: [
      currentUserProvider.overrideWith(
        (ref) => Stream.value(
          UserProfile(id: userId, displayName: 'Ana'),
        ),
      ),
      roomRepositoryProvider.overrideWithValue(roomRepo),
    ],
  );
}

/// Crea una partida de prueba lista para empezar a jugar, con la variante
/// sellada correspondiente al modo ([Match.sprint]/[Match.duel]/[Match.basta]).
Match makeMatch(
  GameMode mode, {
  List<String> wordList = const ['hola', 'mundo', 'tecla'],
  String text = 'hola mundo',
  List<TranslationRound> rounds = const [],
  String dictDirection = 'es-en',
  int duration = 60,
}) {
  final players = <String, PlayerState>{
    'u1': PlayerState(displayName: 'Ana', score: 0),
    'guest1': PlayerState(displayName: 'Rival', score: 0),
  };
  return switch (mode) {
    GameMode.sprint => Match.sprint(
        matchId: 'match-test',
        mode: mode,
        status: 'countdown',
        durationSeconds: duration,
        wordList: wordList,
        text: text,
        players: players,
      ),
    GameMode.duel => Match.duel(
        matchId: 'match-test',
        mode: mode,
        status: 'countdown',
        durationSeconds: duration,
        dictDirection: dictDirection,
        rounds: rounds,
        players: players,
      ),
    GameMode.basta => Match.basta(
        matchId: 'match-test',
        mode: mode,
        status: 'countdown',
        durationSeconds: duration,
        players: players,
      ),
  };
}