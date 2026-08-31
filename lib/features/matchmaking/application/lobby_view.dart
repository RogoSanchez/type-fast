import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/entities/game_mode.dart';
import '../domain/entities/room.dart';
import '../domain/entities/room_player.dart';
import '../domain/host_recovery.dart';
import '../domain/lobby_hint.dart';
import 'room_controller.dart';

/// Qué debe renderizar el lobby para el estado actual de la sala.
enum LobbyViewState {
  loading,
  error,
  closed,
  starting,
  hostReconnecting,
  lobby,
}

/// Todo lo que necesita [LobbyScreen] para renderizarse, ya calculado.
///
/// Antes esta máquina de estados vivía en el `build()` de la pantalla: el
/// orden host-first, `canStart`, la pista bajo el botón de iniciar y el
/// mapeo modo→ruta se recalculaban en cada rebuild.
class LobbyView {
  const LobbyView({
    required this.viewState,
    this.room,
    this.isHost = false,
    this.sortedPlayers = const [],
    this.canStart = false,
    this.hint = LobbyHostHint.none,
    this.meReady = false,
    this.pausedRemainingSeconds = 0,
  });

  final LobbyViewState viewState;
  final Room? room;
  final bool isHost;
  final List<RoomPlayer> sortedPlayers;
  final bool canStart;
  final LobbyHostHint hint;
  final bool meReady;
  final int pausedRemainingSeconds;

  /// Ruta de la partida, ya resuelta por modo. `null` si todavía no hay sala.
  String? get gameRoute => switch (room?.mode) {
        GameMode.duel => '/duel',
        GameMode.basta => '/basta',
        GameMode.sprint => '/sprint',
        null => null,
      };
}

/// Vista derivada de la sala para el lobby online. Family por `roomId`.
final lobbyViewProvider = Provider.family<LobbyView, String>((ref, roomId) {
  final roomAsync = ref.watch(roomStreamProvider(roomId));

  if (roomAsync.isLoading && !roomAsync.hasValue) {
    return const LobbyView(viewState: LobbyViewState.loading);
  }
  if (roomAsync.hasError) {
    return const LobbyView(viewState: LobbyViewState.error);
  }

  final room = roomAsync.value;
  if (room == null) {
    return const LobbyView(viewState: LobbyViewState.closed);
  }
  if (room.matchId != null || room.status == 'starting') {
    return LobbyView(viewState: LobbyViewState.starting, room: room);
  }
  // Camino A: el host perdió la conexión.
  if (room.status == 'paused') {
    if (isHostGraceExpired(room.hostDisconnectedAt)) {
      return LobbyView(viewState: LobbyViewState.closed, room: room);
    }
    return LobbyView(
      viewState: LobbyViewState.hostReconnecting,
      room: room,
      pausedRemainingSeconds: hostGraceRemainingSeconds(room.hostDisconnectedAt),
    );
  }
  if (room.isClosed) {
    return LobbyView(viewState: LobbyViewState.closed, room: room);
  }

  final myUid = ref.watch(currentUserProvider).value?.id;
  final sortedPlayers = room.players.values.toList()
    ..sort((a, b) {
      if (a.isHost != b.isHost) return a.isHost ? -1 : 1;
      return a.joinedAt.compareTo(b.joinedAt);
    });

  return LobbyView(
    viewState: LobbyViewState.lobby,
    room: room,
    isHost: room.hostId == myUid,
    sortedPlayers: sortedPlayers,
    canStart: room.allReady && room.players.length >= 2,
    hint: lobbyHostHint(
      playerCount: room.players.length,
      allReady: room.allReady,
    ),
    meReady: myUid == null ? false : (room.players[myUid]?.ready ?? false),
  );
});
