import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/features/matchmaking/application/room_controller.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room_player.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room_visibility.dart';

import 'helpers/fakes.dart';

/// Jugador de prueba.
RoomPlayer _player(String uid, {required bool isHost, bool ready = false}) =>
    RoomPlayer(
      uid: uid,
      displayName: 'Ana',
      isHost: isHost,
      ready: ready,
      joinedAt: 1,
    );

/// Sala de prueba con [players] o un lobby típico de 2 jugadores.
Room _room({
  String id = 'room-1',
  String hostId = 'u1',
  GameMode mode = GameMode.sprint,
  String code = 'ABCD',
  int maxPlayers = 2,
  int timerSeconds = 60,
  RoomVisibility visibility = RoomVisibility.public,
  String status = 'lobby',
  int? hostDisconnectedAt,
  List<RoomPlayer>? players,
}) {
  final members = players ??
      [
        _player(hostId, isHost: true, ready: true),
        _player('u2', isHost: false, ready: false),
      ];
  final playersById = {for (final p in members) p.uid: p};
  return switch (mode) {
    GameMode.sprint => Room.sprint(
        id: id,
        hostId: hostId,
        hostName: 'Ana',
        mode: mode,
        code: code,
        visibility: visibility,
        maxPlayers: maxPlayers,
        timerSeconds: timerSeconds,
        status: status,
        hostDisconnectedAt: hostDisconnectedAt,
        createdAt: 1,
        players: playersById,
      ),
    GameMode.duel => Room.duel(
        id: id,
        hostId: hostId,
        hostName: 'Ana',
        mode: mode,
        code: code,
        visibility: visibility,
        maxPlayers: maxPlayers,
        timerSeconds: timerSeconds,
        status: status,
        hostDisconnectedAt: hostDisconnectedAt,
        createdAt: 1,
        players: playersById,
      ),
    GameMode.basta => Room.basta(
        id: id,
        hostId: hostId,
        hostName: 'Ana',
        mode: mode,
        code: code,
        visibility: visibility,
        maxPlayers: maxPlayers,
        timerSeconds: timerSeconds,
        status: status,
        hostDisconnectedAt: hostDisconnectedAt,
        createdAt: 1,
        players: playersById,
      ),
  };
}

void main() {
  group('RoomController.crear sala', () {
    test('room: crear sala pasa a inLobby con el usuario como host y settings por defecto', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.inLobby);
        expect(state.isHost, isTrue);
        expect(state.room, isNotNull);
        expect(state.room!.mode, GameMode.sprint);

        // El controller envía los defaults al repo aunque la UI no pase nada:
        // maxPlayers 2, timer del modo y sala pública.
        final call = fake.createRoomCalls.single;
        expect(call['maxPlayers'], 2);
        expect(call['timerSeconds'], 60);
        expect(call['visibility'], RoomVisibility.public);
        expect(call['hostId'], 'u1');

        container.dispose();
      });
    });

    test('room: crear sala usa la duración por defecto del modo (duel 20s)', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.duel);
        async.flushMicrotasks();

        expect(fake.createRoomCalls.single['timerSeconds'], 20);
        container.dispose();
      });
    });

    test('room: crear sala reenvía maxPlayers elegido (multi-jugador)', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.duel, maxPlayers: 4);
        async.flushMicrotasks();

        expect(fake.createRoomCalls.single['maxPlayers'], 4);
        expect(container.read(roomControllerProvider).room?.maxPlayers, 4);
        container.dispose();
      });
    });

    test('room: no se puede bajar el cupo por debajo de los jugadores en sala',
        () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..roomToCreate = _room(
            hostId: 'u1',
            maxPlayers: 4,
            players: [
              _player('u1', isHost: true, ready: true),
              _player('u2', isHost: false, ready: false),
              _player('u3', isHost: false, ready: false),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        // El host crea la sala (queda con 3 jugadores y es anfitrión).
        ctrl.createRoom(GameMode.sprint, maxPlayers: 4);
        async.flushMicrotasks();

        // Subir/bajar a 3 con 3 jugadores dentro: 3 >= 3 sí vale.
        ctrl.updateSettings(maxPlayers: 3);
        async.flushMicrotasks();
        expect(fake.updateSettingsCalls.single['maxPlayers'], 3);

        // Bajar a 2 con 3 jugadores dentro es rechazado sin tocar el repo.
        ctrl.updateSettings(maxPlayers: 2);
        async.flushMicrotasks();
        expect(fake.updateSettingsCalls.length, 1);
        expect(
          container.read(roomControllerProvider).error,
          isNotNull,
        );
        container.dispose();
      });
    });

    test('room: la creación pasa por creating antes de llegar a inLobby', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final statuses = <RoomStatus>[];
        container.listen<RoomState>(roomControllerProvider, (prev, next) {
          statuses.add(next.status);
        });

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        expect(statuses, contains(RoomStatus.creating));
        expect(statuses, contains(RoomStatus.inLobby));
        expect(
          statuses.indexOf(RoomStatus.creating),
          lessThan(statuses.indexOf(RoomStatus.inLobby)),
        );

        container.dispose();
      });
    });

    test('room: crear sala sin sesión activa muestra error de sesión', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = ProviderContainer(
          overrides: [
            currentUserProvider.overrideWith((ref) => Stream.value(null)),
            roomRepositoryProvider.overrideWithValue(fake),
          ],
        );
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.error);
        expect(state.error, 'Inicia sesión para jugar en línea');
        // No llega a tocar el repositorio.
        expect(fake.createRoomCalls, isEmpty);

        container.dispose();
      });
    });
  });

  group('RoomController.unirse por código', () {
    test('room: unirse por código válido pasa a inLobby como invitado', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            hostId: 'host1',
            players: [
              _player('u1', isHost: false, ready: false),
              _player('host1', isHost: true, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinByCode('ABCD');
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.inLobby);
        expect(state.isHost, isFalse);
        expect(state.room?.id, 'room-1');

        // Pasa el código y el uid del usuario al repositorio.
        final call = fake.joinByCodeCalls.single;
        expect(call['code'], 'ABCD');
        expect(call['uid'], 'u1');

        container.dispose();
      });
    });

    test('room: unirse por código inválido devuelve error con mensaje legible', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..returnNullOnJoinByCode = true;
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinByCode('XYZ1');
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.error);
        expect(state.error, 'Código no válido o sala llena/cerrada');
        expect(state.room, isNull);

        container.dispose();
      });
    });

    test('room: unirse a una sala llena, cerrada o privada sin su código devuelve error', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..returnNullOnJoinByCode = true;
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinByCode('FULL');
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.error);
        expect(state.isHost, isFalse);
        expect(state.room, isNull);

        container.dispose();
      });
    });
  });

  group('RoomController.toggleReady', () {
    test('room: toggleReady marca listo cuando el jugador no estaba listo', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: false),
              _player('u2', isHost: false, ready: false),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.toggleReady();
        async.flushMicrotasks();

        expect(
          fake.setReadyCalls.single,
          (roomId: 'room-1', uid: 'u1', ready: true),
        );

        container.dispose();
      });
    });

    test('room: toggleReady desmarca listo cuando el jugador ya estaba listo', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: true),
              _player('u2', isHost: false, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.toggleReady();
        async.flushMicrotasks();

        expect(
          fake.setReadyCalls.single,
          (roomId: 'room-1', uid: 'u1', ready: false),
        );

        container.dispose();
      });
    });

    test('room: toggleReady sin sala no llama al repositorio', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.toggleReady();
        async.flushMicrotasks();

        expect(fake.setReadyCalls, isEmpty);

        container.dispose();
      });
    });
  });

  group('RoomController.iniciar partida', () {
    test('room: el host no inicia con jugadores sin listos y deja error', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..startMatchResult = 'match-1'
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: true),
              _player('u2', isHost: false, ready: false), // sin listo
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.startGame();
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, isNot(RoomStatus.starting));
        expect(state.error, 'Espera a que todos estén listos para empezar');
        expect(fake.startMatchCalls, isEmpty);

        container.dispose();
      });
    });

    test('room: el host no inicia con menos de 2 jugadores', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..startMatchResult = 'match-1'
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.startGame();
        async.flushMicrotasks();

        expect(fake.startMatchCalls, isEmpty);
        expect(
          container.read(roomControllerProvider).status,
          isNot(RoomStatus.starting),
        );

        container.dispose();
      });
    });

    test('room: el host inicia la partida cuando todos están listos', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..startMatchResult = 'match-1'
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: true),
              _player('u2', isHost: false, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.startGame();
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(fake.startMatchCalls, ['room-1']);
        expect(state.status, RoomStatus.starting);

        container.dispose();
      });
    });

    test('room: un invitado no puede iniciar la partida aunque todos estén listos', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..startMatchResult = 'match-1'
          ..currentRoom = _room(
            hostId: 'host1',
            players: [
              _player('u1', isHost: false, ready: true),
              _player('host1', isHost: true, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinByCode('ABCD');
        async.flushMicrotasks();

        ctrl.startGame();
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.isHost, isFalse);
        expect(fake.startMatchCalls, isEmpty);
        expect(state.status, RoomStatus.inLobby);

        container.dispose();
      });
    });

    test('room: si el repositorio no devuelve matchId el arranque falla con error', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..startMatchResult = null
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: true),
              _player('u2', isHost: false, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.startGame();
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(fake.startMatchCalls, ['room-1']);
        expect(state.status, isNot(RoomStatus.starting));
        expect(state.error, 'No se pudo iniciar la partida');

        container.dispose();
      });
    });
  });

  group('RoomController.salas públicas (regresión Ideas Robert.md)', () {
    test('room: joinPublic pasa el modo al repositorio para validar dentro de la transacción', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            hostId: 'host1',
            players: [
              _player('u1', isHost: false, ready: false),
              _player('host1', isHost: true, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinPublic('room-1', mode: GameMode.sprint);
        async.flushMicrotasks();

        // El controller reenvía el modo al repo: ahí es donde se rechaza una
        // sala de otro modo (regresión del bug de "Ideas Robert.md").
        final call = fake.joinRoomCalls.single;
        expect(call['roomId'], 'room-1');
        expect(call['mode'], GameMode.sprint);

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.inLobby);
        expect(state.isHost, isFalse);

        container.dispose();
      });
    });

    test('room: joinPublic de una sala de otro modo es rechazado y devuelve error', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()..returnNullOnJoin = true;
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinPublic('room-otro-modo', mode: GameMode.duel);
        async.flushMicrotasks();

        expect(fake.joinRoomCalls.single['mode'], GameMode.duel);
        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.error);
        expect(state.error, 'La sala está llena o ya no admite jugadores');

        container.dispose();
      });
    });

    test('room: joinPublic infiere el modo del listado público si no se indica', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..publicRooms = [
            _room(id: 'room-pub', mode: GameMode.sprint),
          ]
          ..currentRoom = _room(
            id: 'room-pub',
            hostId: 'host1',
            players: [
              _player('u1', isHost: false, ready: false),
              _player('host1', isHost: true, ready: true),
            ],
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();
        // Precarga el listado público del modo sprint para la inferencia.
        container.read(publicRoomsProvider(GameMode.sprint));
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinPublic('room-pub');
        async.flushMicrotasks();

        expect(fake.joinRoomCalls.single['mode'], GameMode.sprint);
        expect(
          container.read(roomControllerProvider).status,
          RoomStatus.inLobby,
        );

        container.dispose();
      });
    });
  });

  group('RoomController.ajustes y abandono', () {
    test('room: solo el host puede actualizar los ajustes', () {
      fakeAsync((async) {
        // El host sí actualiza.
        final fakeHost = FakeRoomRepository();
        final hostContainer = makeRoomContainer(fakeHost);
        hostContainer.read(currentUserProvider);
        async.flushMicrotasks();

        final hostCtrl = hostContainer.read(roomControllerProvider.notifier);
        hostCtrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        hostCtrl.updateSettings(
          timerSeconds: 90,
          visibility: RoomVisibility.private,
        );
        async.flushMicrotasks();

        final hostCall = fakeHost.updateSettingsCalls.single;
        expect(hostCall['timerSeconds'], 90);
        expect(hostCall['visibility'], RoomVisibility.private);
        hostContainer.dispose();

        // El invitado no llega al repositorio.
        final fakeGuest = FakeRoomRepository()
          ..currentRoom = _room(
            hostId: 'host1',
            players: [
              _player('u1', isHost: false, ready: false),
              _player('host1', isHost: true, ready: true),
            ],
          );
        final guestContainer = makeRoomContainer(fakeGuest);
        guestContainer.read(currentUserProvider);
        async.flushMicrotasks();

        final guestCtrl = guestContainer.read(roomControllerProvider.notifier);
        guestCtrl.joinByCode('ABCD');
        async.flushMicrotasks();

        guestCtrl.updateSettings(timerSeconds: 90);
        async.flushMicrotasks();

        expect(fakeGuest.updateSettingsCalls, isEmpty);
        guestContainer.dispose();
      });
    });

    test('room: updateSettings reenvía dirección y categoría del duelo', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.duel);
        async.flushMicrotasks();

        ctrl.updateSettings(
          timerSeconds: 60,
          visibility: RoomVisibility.private,
          direction: TranslationDirection.enToEs,
          category: 'adjetivos',
        );
        async.flushMicrotasks();

        final call = fake.updateSettingsCalls.single;
        expect(call['roomId'], 'room-1');
        expect(call['timerSeconds'], 60);
        expect(call['visibility'], RoomVisibility.private);
        expect(call['dictDirection'], 'en-es');
        expect(call['category'], 'adjetivos');
        container.dispose();
      });
    });

    test('room: leaveRoom vuelve a idle y avisa al repositorio', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        ctrl.leaveRoom();
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.idle);
        expect(state.room, isNull);
        expect(fake.leaveRoomCalls.single, (roomId: 'room-1', uid: 'u1'));

        container.dispose();
      });
    });
  });

  group('RoomController.recuperación del host (Camino A)', () {
    test('room: el host dispara recoverHostRoom al detectar su sala en paused', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..roomToCreate = _room(
            status: 'paused',
            hostDisconnectedAt: now - 5000, // desconexión reciente (< 30s)
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        // La UI replica la sala 'paused' al RoomState y el controlador pide la
        // recuperación al repositorio.
        expect(fake.recoverHostRoomCalls, ['room-1']);
        // El fake (como el repo real) restaura la sala a lobby.
        expect(fake.currentRoom?.status, 'lobby');
        expect(fake.currentRoom?.hostDisconnectedAt, isNull);

        container.dispose();
      });
    });

    test('room: un invitado NO dispara recoverHostRoom (solo el host puede', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            hostId: 'host1',
            status: 'paused',
            hostDisconnectedAt: now - 5000,
          );
        final container = makeRoomContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.joinByCode('ABCD');
        async.flushMicrotasks();

        expect(fake.recoverHostRoomCalls, isEmpty);
        // La sala sigue en pausa para el invitado (la gestiona la UI con el
        // countdown de reconexión).
        expect(fake.currentRoom?.status, 'paused');

        container.dispose();
      });
    });
  });

  group('RoomController.persistencia del roomId del host (Camino A)', () {
    test('room: crear sala guarda el roomId del host en prefs', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final prefs = FakeUserPrefsRepository();
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();

        expect(prefs.lastHostedRoomId, 'room-1');
        expect(prefs.setLastHostedRoomCalls, ['room-1']);

        container.dispose();
      });
    });

    test('room: leaveRoom limpia el roomId guardado del host', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final prefs = FakeUserPrefsRepository();
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();
        expect(prefs.lastHostedRoomId, 'room-1');

        ctrl.leaveRoom();
        async.flushMicrotasks();

        expect(prefs.lastHostedRoomId, isNull);
        expect(prefs.clearLastHostedRoomCalls, greaterThan(0));

        container.dispose();
      });
    });

    test('room: startGame limpia el roomId guardado del host', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..roomToCreate = _room(
            players: [
              _player('u1', isHost: true, ready: true),
              _player('u2', isHost: false, ready: true),
            ],
          )
          ..startMatchResult = 'match-x';
        final prefs = FakeUserPrefsRepository();
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();
        expect(prefs.lastHostedRoomId, 'room-1');

        ctrl.startGame();
        async.flushMicrotasks();

        expect(prefs.lastHostedRoomId, isNull);
        expect(prefs.clearLastHostedRoomCalls, 1);

        container.dispose();
      });
    });

    test('room: reset limpia el roomId guardado del host', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final prefs = FakeUserPrefsRepository();
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.createRoom(GameMode.sprint);
        async.flushMicrotasks();
        expect(prefs.lastHostedRoomId, 'room-1');

        ctrl.reset();
        async.flushMicrotasks();

        expect(prefs.lastHostedRoomId, isNull);
        expect(prefs.clearLastHostedRoomCalls, greaterThan(0));

        container.dispose();
      });
    });

    test('room: enterRecoveredRoom deja al host en lobby sin limpiar el roomId', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository();
        final prefs = FakeUserPrefsRepository()..lastHostedRoomId = 'room-9';
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(roomControllerProvider.notifier);
        ctrl.enterRecoveredRoom(_room(id: 'room-9', status: 'lobby'));
        async.flushMicrotasks();

        final state = container.read(roomControllerProvider);
        expect(state.status, RoomStatus.inLobby);
        expect(state.isHost, isTrue);
        // No se limpia: la sala sigue siendo recuperable si el host vuelve a
        // caer antes de iniciar la partida.
        expect(prefs.lastHostedRoomId, 'room-9');
        expect(prefs.clearLastHostedRoomCalls, 0);

        // Las acciones del lobby (abandonar) funcionan con el estado restaurado.
        ctrl.leaveRoom();
        async.flushMicrotasks();
        expect(fake.leaveRoomCalls.single, (roomId: 'room-9', uid: 'u1'));

        container.dispose();
      });
    });
  });

  group('recoverMyRoomProvider (detección previa a la notificación flotante)', () {
    test('devuelve la sala del host en paused dentro de la gracia (< 30s)', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            status: 'paused',
            hostDisconnectedAt: now - 5000,
          );
        final prefs = FakeUserPrefsRepository()..lastHostedRoomId = 'room-1';
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        Room? result;
        container.read(recoverMyRoomProvider.future).then((r) => result = r);
        async.flushMicrotasks();

        expect(result?.id, 'room-1');
        expect(result?.status, 'paused');

        container.dispose();
      });
    });

    test('devuelve null si la sala venció la gracia y limpia el roomId', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            status: 'paused',
            hostDisconnectedAt: now - 61000, // > 1 min: ya no es recuperable
          );
        final prefs = FakeUserPrefsRepository()..lastHostedRoomId = 'room-1';
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        Room? result;
        container.read(recoverMyRoomProvider.future).then((r) => result = r);
        async.flushMicrotasks();

        expect(result, isNull);
        expect(prefs.lastHostedRoomId, isNull);
        expect(prefs.clearLastHostedRoomCalls, 1);

        container.dispose();
      });
    });

    test('devuelve null si la sala no está en paused (ya se recuperó o cerró)', () {
      fakeAsync((async) {
        final fake = FakeRoomRepository()
          ..currentRoom = _room(status: 'lobby');
        final prefs = FakeUserPrefsRepository()..lastHostedRoomId = 'room-1';
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        Room? result;
        container.read(recoverMyRoomProvider.future).then((r) => result = r);
        async.flushMicrotasks();

        expect(result, isNull);
        expect(prefs.lastHostedRoomId, 'room-1'); // no se toca: no es el caso

        container.dispose();
      });
    });

    test('recoverHostRoom purga la sala vencida (> 1 min) en vez de restaurarla', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            status: 'paused',
            hostDisconnectedAt: now - 61000,
          );
        final prefs = FakeUserPrefsRepository()..lastHostedRoomId = 'room-1';
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        // La sala ya venció el plazo: la recuperación debe purgarla.
        container.read(roomRepositoryProvider).recoverHostRoom('room-1');
        async.flushMicrotasks();

        expect(fake.deleteHostRoomCalls, ['room-1']);
        expect(fake.currentRoom, isNull);

        container.dispose();
      });
    });

    test('recoverHostRoom restaura la sala dentro de la gracia (< 1 min)', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            status: 'paused',
            hostDisconnectedAt: now - 5000,
          );
        final prefs = FakeUserPrefsRepository()..lastHostedRoomId = 'room-1';
        final container = makeRoomContainer(fake, prefs: prefs);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        container.read(roomRepositoryProvider).recoverHostRoom('room-1');
        async.flushMicrotasks();

        expect(fake.deleteHostRoomCalls, isEmpty);
        expect(fake.currentRoom?.status, 'lobby');
        expect(fake.currentRoom?.hostDisconnectedAt, isNull);

        container.dispose();
      });
    });

    test('recoverMyRoomProvider devuelve null sin roomId guardado (aunque haya sesión)', () {
      fakeAsync((async) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final fake = FakeRoomRepository()
          ..currentRoom = _room(
            status: 'paused',
            hostDisconnectedAt: now - 5000,
          );
        final container = makeRoomContainer(fake, userId: 'u1');
        container.read(currentUserProvider);
        async.flushMicrotasks();

        Room? result;
        container.read(recoverMyRoomProvider.future).then((r) => result = r);
        async.flushMicrotasks();

        expect(result, isNull); // sin roomId guardado

        container.dispose();
      });
    });
  });
}
