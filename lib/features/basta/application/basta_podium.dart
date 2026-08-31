import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ranking.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../offline/application/offline_providers.dart';
import '../../offline/application/offline_room_controller.dart';
import 'basta_controller.dart';

/// Una fila del podio de basta, ya resuelta para los tres transportes
/// (práctica, LAN y online).
@immutable
class BastaPodiumEntry {
  const BastaPodiumEntry({
    required this.id,
    required this.displayName,
    required this.points,
    required this.isMe,
    required this.isHost,
    required this.ready,
    this.avatarId = 'default',
  });

  /// Uid en online/práctica, `deviceId` en LAN.
  final String id;

  final String displayName;
  final int points;
  final bool isMe;
  final bool isHost;
  final bool ready;
  final String avatarId;
}

/// Vista completa de la pantalla de resultados de basta.
@immutable
class BastaPodiumView {
  const BastaPodiumView({
    required this.entries,
    required this.isPractice,
    required this.isLan,
    required this.myId,
    required this.allOthersReady,
    required this.othersReadyCount,
    required this.othersPendingCount,
    required this.myReady,
    required this.lastRound,
    required this.winnerIds,
  });

  /// Jugadores ordenados por puntos, de mayor a menor.
  final List<BastaPodiumEntry> entries;

  final bool isPractice;
  final bool isLan;

  /// Identificador del jugador local en el transporte activo.
  final String myId;

  /// Todos los demás marcaron "Listo": el host ya puede avanzar de ronda.
  final bool allOthersReady;

  final int othersReadyCount;
  final int othersPendingCount;
  final bool myReady;

  /// Última ronda: el host cierra la partida en vez de arrancar otra.
  final bool lastRound;

  /// Ids del primer puesto: uno solo si hay ganador único, dos o más si el
  /// primer puesto quedó empatado.
  final Set<String> winnerIds;
}

/// Podio de basta unificado.
///
/// Antes cada una de estas reglas —qué ids entran al podio, cómo se suman los
/// puntos, quién falta marcar "Listo" y cómo se resuelve cada nombre— se
/// recalculaba dentro del `build()` de la pantalla, con tres ramas anidadas
/// por transporte.
final bastaPodiumProvider = Provider<BastaPodiumView>((ref) {
  final state = ref.watch(bastaControllerProvider);
  final offline = ref.watch(offlineRoomControllerProvider);
  final user = ref.watch(currentUserProvider).value;

  final isPractice = state.isPractice;
  final isLan = offline.matchSession?.mode == 'basta';

  // En práctica no hay nodo en red: se evita mirar un match online previo.
  final match = isPractice || isLan ? null : ref.watch(activeMatchProvider).value;
  final bMatch = match is BastaMatch ? match : null;

  final myUid = user?.id;
  final myDeviceId =
      ref.watch(deviceIdentityProvider).value?.deviceId ?? myUid ?? 'local';
  final myId = isLan ? myDeviceId : (myUid ?? 'local');

  final lanRoom = offline.room;
  final myName = isLan
      ? (lanRoom?.players
              .where((p) => p.deviceId == myDeviceId)
              .map((p) => p.displayName)
              .firstOrNull ??
          user?.displayName ??
          '')
      : user?.displayName ?? '';

  // Puntos ACTUALES: el marcador acumulado + la ronda en curso. Al terminar
  // (`finished`), el acumulado ya lo incluye todo.
  int pointsOf(String id) => state.finished
      ? (state.scores[id] ?? 0)
      : (state.scores[id] ?? 0) + (state.score?.totalByPlayer[id] ?? 0);

  String nameOf(String id) {
    if (isLan) {
      final fromRoom = lanRoom?.players
          .where((p) => p.deviceId == id)
          .map((p) => p.displayName)
          .firstOrNull;
      if (fromRoom != null && fromRoom.isNotEmpty) return fromRoom;
      return id == myDeviceId ? myName : id;
    }
    final fromMatch = bMatch?.players[id]?.displayName;
    if (fromMatch != null && fromMatch.isNotEmpty) return fromMatch;
    return id == myUid ? myName : id;
  }

  String avatarIdOf(String id) {
    if (isLan) {
      return lanRoom?.players
              .where((p) => p.deviceId == id)
              .map((p) => p.avatarId)
              .firstOrNull ??
          'default';
    }
    if (isPractice && id == myUid) {
      return user?.avatarId ?? 'default';
    }
    // En online, no tenemos los avatares en el match. Se usan los defaults.
    return 'default';
  }

  // Ids del podio: todos los jugadores del nodo y quien haya respondido.
  final podiumIds = isPractice
      ? <String>{myUid ?? 'local'}
      : isLan
          ? <String>{
              ...?lanRoom?.players.map((p) => p.deviceId),
              ...state.scores.keys,
            }
          : <String>{...?bMatch?.players.keys, ...?bMatch?.answers.keys};

  final rankedIds = podiumIds.toList()
    ..sort((a, b) => pointsOf(b).compareTo(pointsOf(a)));

  final entries = [
    for (final id in rankedIds)
      BastaPodiumEntry(
        id: id,
        displayName: nameOf(id),
        points: pointsOf(id),
        isMe: id == myId,
        isHost: state.isHost && id == myId,
        // En práctica la única ronda ya acabó: se muestra "Listo".
        ready: isPractice || state.ready.contains(id),
        avatarId: avatarIdOf(id),
      ),
  ];

  // A quiénes espera el host para avanzar de ronda o cerrar. Se espera a TODOS
  // los jugadores, no solo a los que ya tengan respuestas visibles: el host
  // puede corregir más rápido que la propagación del resto.
  final othersPending = (!state.isHost || isPractice)
      ? const <String>[]
      : isLan
          ? (lanRoom?.players
                  .where((p) => p.deviceId != myDeviceId)
                  .map((p) => p.deviceId)
                  .toList() ??
              const <String>[])
          : bMatch == null || myUid == null
              ? const <String>[]
              : bMatch.players.keys.where((u) => u != myUid).toList();

  // Ids del primer puesto: si el líder queda empatado en puntos con el
  // segundo, se consideran ganadores todos los que compartan ese puntaje.
  final rank = rankWithTiebreak<BastaPodiumEntry>(
    entries,
    (a, b) => b.points.compareTo(a.points),
  );
  final winnerIds = entries.isEmpty
      ? const <String>{}
      : rank.isDraw
          ? entries
              .where((e) => e.points == rank.ranked.first.points)
              .map((e) => e.id)
              .toSet()
          : {rank.ranked.first.id};

  return BastaPodiumView(
    entries: entries,
    isPractice: isPractice,
    isLan: isLan,
    myId: myId,
    allOthersReady: othersPending.every(state.ready.contains),
    othersReadyCount: othersPending.where(state.ready.contains).length,
    othersPendingCount: othersPending.length,
    myReady: state.ready.contains(myId),
    lastRound: state.currentRound >= state.totalRounds,
    winnerIds: winnerIds,
  );
});
