import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matchmaking/domain/lobby_hint.dart';
import '../domain/entities/lan_player.dart';
import '../domain/entities/lan_room.dart';
import 'offline_providers.dart';
import 'offline_room_controller.dart';

/// Qué debe renderizar el lobby LAN para el estado actual.
enum LanLobbyViewState { connectionLost, noRoom, lobby }

/// Espejo de `LobbyView` (online) sobre `OfflineRoomState` +
/// `deviceIdentityProvider`.
class LanLobbyView {
  const LanLobbyView({
    required this.viewState,
    this.room,
    this.isHost = false,
    this.sortedPlayers = const [],
    this.canStart = false,
    this.hint = LobbyHostHint.none,
    this.meReady = false,
    this.myDeviceId,
  });

  final LanLobbyViewState viewState;
  final LanRoom? room;
  final bool isHost;
  final List<LanPlayer> sortedPlayers;
  final bool canStart;
  final LobbyHostHint hint;
  final bool meReady;

  /// Id local, para que la pantalla resalte "tú" en la lista de jugadores.
  final String? myDeviceId;
}

final lanLobbyViewProvider = Provider<LanLobbyView>((ref) {
  final state = ref.watch(offlineRoomControllerProvider);
  final myDeviceId = ref.watch(deviceIdentityProvider).value?.deviceId;

  if (state.connectionLost) {
    return const LanLobbyView(viewState: LanLobbyViewState.connectionLost);
  }
  final room = state.room;
  if (room == null) {
    return const LanLobbyView(viewState: LanLobbyViewState.noRoom);
  }

  final sortedPlayers = [...room.players]
    ..sort((a, b) {
      if (a.isHost != b.isHost) return a.isHost ? -1 : 1;
      return a.joinedAt.compareTo(b.joinedAt);
    });
  final me = room.players.where((p) => p.deviceId == myDeviceId);

  return LanLobbyView(
    viewState: LanLobbyViewState.lobby,
    room: room,
    // `state.isHost` no siempre alcanza: al reconectar como host antes de que
    // el controller termine de sincronizarse, el único indicio fiable es que
    // el device id de la sala coincida con el propio.
    isHost: state.isHost || room.hostDeviceId == myDeviceId,
    sortedPlayers: sortedPlayers,
    canStart: state.canStart,
    hint: lobbyHostHint(playerCount: room.players.length, allReady: room.allReady),
    meReady: me.isEmpty ? false : me.first.ready,
    myDeviceId: myDeviceId,
  );
});
