import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/matchmaking/application/lobby_view.dart';
import 'package:type_fast/features/matchmaking/application/room_controller.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room_player.dart';
import 'package:type_fast/features/matchmaking/domain/host_recovery.dart';
import 'package:type_fast/features/matchmaking/domain/lobby_hint.dart';
import 'package:type_fast/features/offline/application/offline_room_controller.dart';
import 'package:type_fast/features/offline/domain/entities/lan_player.dart';
import 'package:type_fast/features/offline/domain/entities/lan_room.dart';

import 'helpers/fakes.dart';

RoomPlayer _player(String uid, {required bool isHost, bool ready = false, int joinedAt = 1}) =>
    RoomPlayer(uid: uid, displayName: uid, isHost: isHost, ready: ready, joinedAt: joinedAt);

Room _room({
  String id = 'room-1',
  String hostId = 'host1',
  String status = 'lobby',
  int? hostDisconnectedAt,
  String? matchId,
  Map<String, RoomPlayer>? players,
}) =>
    Room.sprint(
      id: id,
      hostId: hostId,
      hostName: 'Ana',
      mode: GameMode.sprint,
      code: 'ABCD',
      maxPlayers: 4,
      timerSeconds: 60,
      status: status,
      hostDisconnectedAt: hostDisconnectedAt,
      matchId: matchId,
      createdAt: 1,
      players: players ??
          {
            hostId: _player(hostId, isHost: true, ready: true),
            'guest1': _player('guest1', isHost: false, ready: false, joinedAt: 2),
          },
    );

void main() {
  group('host_recovery (funciones puras)', () {
    test('sin desconexión previa (0/null), no expira y queda la ventana completa', () {
      expect(isHostGraceExpired(null), isFalse);
      expect(isHostGraceExpired(0), isFalse);
      expect(hostGraceRemainingSeconds(null), 60);
    });

    test('dentro de la ventana, calcula los segundos restantes', () {
      final at = DateTime.now().millisecondsSinceEpoch - 20000;
      expect(isHostGraceExpired(at), isFalse);
      expect(hostGraceRemainingSeconds(at), inInclusiveRange(35, 41));
    });

    test('pasados los 60 s, expira y el restante queda en 0', () {
      final at = DateTime.now().millisecondsSinceEpoch - 61000;
      expect(isHostGraceExpired(at), isTrue);
      expect(hostGraceRemainingSeconds(at), 0);
    });
  });

  group('lobbyHostHint', () {
    test('menos de 2 jugadores: esperando jugadores', () {
      expect(
        lobbyHostHint(playerCount: 1, allReady: true),
        LobbyHostHint.waitingPlayers,
      );
    });

    test('2+ jugadores pero no todos listos', () {
      expect(
        lobbyHostHint(playerCount: 2, allReady: false),
        LobbyHostHint.allMustBeReady,
      );
    });

    test('2+ jugadores y todos listos: sin pista', () {
      expect(lobbyHostHint(playerCount: 2, allReady: true), LobbyHostHint.none);
    });
  });

  group('lobbyViewProvider', () {
    test('sin sala (cerrada/inexistente) devuelve estado closed', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..currentRoom = null;
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        container.read(lobbyViewProvider('room-1'));
        async.flushMicrotasks();

        expect(container.read(lobbyViewProvider('room-1')).viewState, LobbyViewState.closed);
        container.dispose();
      });
    });

    test('con matchId ya asignado, estado starting y ruta según el modo', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..currentRoom = _room(matchId: 'm1');
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        container.read(lobbyViewProvider('room-1'));
        async.flushMicrotasks();

        final view = container.read(lobbyViewProvider('room-1'));
        expect(view.viewState, LobbyViewState.starting);
        expect(view.gameRoute, '/sprint');
        container.dispose();
      });
    });

    test('host desconectado dentro de la ventana: hostReconnecting con segundos', () {
      fakeAsync((async) {
        final at = DateTime.now().millisecondsSinceEpoch - 10000;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(status: 'paused', hostDisconnectedAt: at);
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        container.read(lobbyViewProvider('room-1'));
        async.flushMicrotasks();

        final view = container.read(lobbyViewProvider('room-1'));
        expect(view.viewState, LobbyViewState.hostReconnecting);
        expect(view.pausedRemainingSeconds, inInclusiveRange(45, 51));
        container.dispose();
      });
    });

    test('host desconectado más allá de la ventana: closed', () {
      fakeAsync((async) {
        final at = DateTime.now().millisecondsSinceEpoch - 61000;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(status: 'paused', hostDisconnectedAt: at);
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        container.read(lobbyViewProvider('room-1'));
        async.flushMicrotasks();

        expect(container.read(lobbyViewProvider('room-1')).viewState, LobbyViewState.closed);
        container.dispose();
      });
    });

    test('orden host-first y luego por joinedAt; canStart exige 2+ y todos listos', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..currentRoom = _room(players: {
            'guest2': _player('guest2', isHost: false, ready: true, joinedAt: 3),
            'guest1': _player('guest1', isHost: false, ready: true, joinedAt: 2),
            'host1': _player('host1', isHost: true, ready: true, joinedAt: 1),
          });
        final container = makeRoomContainer(fake, userId: 'host1');
        container.read(currentUserProvider);
        container.read(lobbyViewProvider('room-1'));
        async.flushMicrotasks();

        final view = container.read(lobbyViewProvider('room-1'));
        expect(view.viewState, LobbyViewState.lobby);
        expect(view.sortedPlayers.map((p) => p.uid), ['host1', 'guest1', 'guest2']);
        expect(view.isHost, isTrue);
        expect(view.canStart, isTrue);
        expect(view.hint, LobbyHostHint.none);
        container.dispose();
      });
    });

    test('con un jugador sin listo, canStart es falso y hay pista', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..currentRoom = _room();
        final container = makeRoomContainer(fake, userId: 'guest1');
        container.read(currentUserProvider);
        container.read(lobbyViewProvider('room-1'));
        async.flushMicrotasks();

        final view = container.read(lobbyViewProvider('room-1'));
        expect(view.canStart, isFalse);
        expect(view.hint, LobbyHostHint.allMustBeReady);
        expect(view.isHost, isFalse);
        expect(view.meReady, isFalse);
        container.dispose();
      });
    });
  });

  group('RoomController.joinByCode: validación', () {
    test('normaliza espacios y minúsculas antes de unirse', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..currentRoom = _room();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        container.read(roomControllerProvider.notifier).joinByCode(' abcd ');
        async.flushMicrotasks();

        expect(fake.joinByCodeCalls.single['code'], 'ABCD');
        container.dispose();
      });
    });

    test('un código que no tiene 4 caracteres se rechaza sin llamar al repositorio', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..currentRoom = _room();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        container.read(roomControllerProvider.notifier).joinByCode('AB');
        async.flushMicrotasks();

        expect(fake.joinByCodeCalls, isEmpty);
        expect(container.read(roomControllerProvider).status, RoomStatus.error);
        container.dispose();
      });
    });
  });

  group('lanLobbyViewProvider', () {
    LanRoom lanRoom({
      String hostDeviceId = 'host-device',
      List<LanPlayer>? players,
    }) =>
        LanRoom(
          id: 'lan-1',
          code: 'AB12',
          hostDeviceId: hostDeviceId,
          hostName: 'Ana',
          mode: 'sprint',
          maxPlayers: 4,
          timerSeconds: 60,
          players: players ??
              [
                LanPlayer(deviceId: hostDeviceId, displayName: 'Ana', avatarId: 'default', isHost: true, ready: true, joinedAt: 1),
                LanPlayer(deviceId: 'guest-device', displayName: 'Beto', avatarId: 'default', ready: false, joinedAt: 2),
              ],
        );

    test('sin sala, estado noRoom', () {
      final state = OfflineRoomState();
      expect(state.canStart, isFalse);
    });

    test('canStart exige 2+ jugadores y todos listos, igual que la sala online', () {
      final notReady = OfflineRoomState(room: lanRoom());
      expect(notReady.canStart, isFalse);

      final allReady = OfflineRoomState(
        room: lanRoom(players: [
          LanPlayer(deviceId: 'a', displayName: 'A', avatarId: 'default', isHost: true, ready: true, joinedAt: 1),
          LanPlayer(deviceId: 'b', displayName: 'B', avatarId: 'default', ready: true, joinedAt: 2),
        ]),
      );
      expect(allReady.canStart, isTrue);
    });
  });
}
