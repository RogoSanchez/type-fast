import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/entities/game_mode.dart';
import '../domain/entities/match.dart';
import '../domain/repositories/match_repository.dart';
import 'room_controller.dart';

/// Estado del matchmaking del jugador.
enum MatchmakingStatus { idle, searching, matched, cancelled, error }

class MatchmakingState {
  const MatchmakingState({
    this.status = MatchmakingStatus.idle,
    this.roomId,
    this.matchId,
    this.error,
    this.isHost = false,
    this.mode,
    this.code,
  });

  final MatchmakingStatus status;
  final String? roomId;
  final String? matchId;
  final String? error;
  final bool isHost;
  final GameMode? mode;
  final String? code;

  MatchmakingState copyWith({
    MatchmakingStatus? status,
    String? roomId,
    String? matchId,
    String? error,
    bool? isHost,
    GameMode? mode,
    String? code,
    bool clearMode = false,
  }) =>
      MatchmakingState(
        status: status ?? this.status,
        roomId: roomId ?? this.roomId,
        matchId: matchId ?? this.matchId,
        error: error,
        isHost: isHost ?? this.isHost,
        mode: clearMode ? null : (mode ?? this.mode),
        code: code ?? this.code,
      );
}

/// Motor interno (legacy) de arranque de partida: auto-matchmaking.
///
/// La UI ya NO lo invoca: el flujo actual de salas pasa por [RoomController]
/// (crear/unirse a sala → lobby → `startGame()`, que crea el match vía
/// `FirebaseRoomRepository.startMatch()`). Este controlador se conserva como
/// motor legacy reutilizable (T16):
/// - Si existe una sala libre del mismo modo, el jugador se une.
/// - Si no, crea una sala y espera a que llegue un rival.
/// - El anfitrión crea el nodo `activeMatches` y guarda su id en la sala;
///   ambos jugadores lo leen y empiezan a observar la partida.
///
/// Sus tests (`test/matchmaking_controller_test.dart`) lo cubren, y
/// [activeMatchProvider] lo consulta como fuente legacy del `matchId` (además
/// de la del flujo de salas), así que NO se borra: solo se documenta su
/// estatus de legacy.
class MatchmakingController extends StateNotifier<MatchmakingState> {
  MatchmakingController(this._repo, this._ref)
      : super(const MatchmakingState());

  final MatchRepository _repo;
  final Ref _ref;

  /// DEPRECATED (flujo legacy): la UI ya no llama a `findMatch()`; el flujo
  /// de salas arranca la partida con `RoomController.startGame()` →
  /// `FirebaseRoomRepository.startMatch()`. Se conserva (con sus tests)
  /// como motor interno/legacy de auto-matchmaking.
  ///
  /// Inicia la búsqueda de rival para el modo indicado.
  Future<void> findMatch(GameMode mode) async {
    final user = _ref.read(currentUserProvider).value;
    if (user == null) {
      state = state.copyWith(
        status: MatchmakingStatus.error,
        error: 'Inicia sesión para jugar en línea',
      );
      return;
    }

    state = state.copyWith(
      status: MatchmakingStatus.searching,
      roomId: null,
      matchId: null,
      mode: mode,
    );

    // Limpiar salas huérfanas antes de buscar.
    await _repo.cleanupStaleRooms();

    try {
      // 1) Intentar unirse a una sala existente (atómico). Si la reserva
      // falla porque otro jugador llegó antes, buscar otra o crear una.
      for (var attempt = 0; attempt < 3; attempt++) {
        final existing = await _repo.findWaitingRoom(mode);
        if (existing == null) break;

        final joined = await _repo.joinRoom(
          roomId: existing,
          userId: user.id,
          displayName: user.displayName,
        );
        if (!joined) continue; // perder la carrera: intentar otra sala

        final roomCode = await _repo.getRoomCode(existing);
        state = state.copyWith(roomId: existing, isHost: false, code: roomCode);
        // El host creará la partida; esperamos el matchId en la sala.
        final matchId = await _repo.waitForMatchId(existing);
        if (matchId == null) {
          // El host nunca creó la partida: limpiar y salir.
          await _repo.leaveRoom(existing);
          throw Exception('La sala se cerró antes de empezar');
        }
        // La sala ya cumplió su función: la cerramos para que nadie
        // vuelva a encontrarla en futuros matchmaking.
        await _repo.leaveRoom(existing);
        state = state.copyWith(
          status: MatchmakingStatus.matched,
          matchId: matchId,
        );
        return;
      }

      // 2) Crear sala nueva y esperar rival.
      final roomId = await _repo.createRoom(
        userId: user.id,
        displayName: user.displayName,
        mode: mode,
      );
      final code = await _repo.getRoomCode(roomId);
      state = state.copyWith(roomId: roomId, isHost: true, code: code);

      final rivalJoined = await _repo.waitForRival(roomId);
      if (!rivalJoined) {
        // Nadie se unió: cerrar la sala para no dejar huérfanos.
        await _repo.leaveRoom(roomId);
        state = state.copyWith(status: MatchmakingStatus.cancelled);
        return;
      }

      final guest = await _repo.getRoomGuest(roomId);
      final matchId = await _repo.createMatch(
        hostId: user.id,
        // Motor legacy 1v1: solo host + invitado.
        players: {
          user.id: user.displayName,
          guest.id: guest.displayName,
        },
        mode: mode,
        durationSeconds: mode.defaultDuration,
      );
      await _repo.linkMatchId(roomId, matchId);
      // El host marca la partida como 'playing' (con serverTimestamp).
      await _repo.startMatch(matchId, mode.defaultDuration);

      state = state.copyWith(
        status: MatchmakingStatus.matched,
        matchId: matchId,
      );
    } catch (e) {
      state = state.copyWith(
        status: MatchmakingStatus.error,
        error: e.toString(),
      );
    }
  }

  /// DEPRECATED (flujo legacy): pareja de [findMatch] — abandonar una sala
  /// en el flujo actual se hace con `RoomController.leaveRoom()`. Se conserva
  /// para no romper a los consumidores legacy del [MatchmakingController].
  Future<void> cancel() async {
    final roomId = state.roomId;
    if (roomId != null) await _repo.leaveRoom(roomId);
    state = const MatchmakingState(status: MatchmakingStatus.cancelled);
  }

  /// Devuelve el estado a idle, tras una partida terminada.
  void reset() {
    state = const MatchmakingState();
  }
}

/// Estado en vivo de la partida activa del jugador.
///
/// El `matchId` puede venir de DOS fuentes, según el flujo que haya creado la
/// partida (ACOPLAMIENTO lobby → partida, resuelto en T16):
///  - Flujo viejo (auto-matchmaking): `matchmakingControllerProvider.matchId`,
///    que el propio `MatchmakingController.findMatch()` siembra al emparejar.
///  - Flujo nuevo (salas del lobby): `roomControllerProvider.room?.matchId`,
///    que `RoomController.startGame()` → `FirebaseRoomRepository.startMatch()`
///    escribe en la sala `rooms/{roomId}`. El `RoomController` sincroniza ese
///    valor en su estado vía `_syncLiveRoom`, así que la pantalla de juego lo
///    ve aunque el `MatchmakingController` nunca se entere de la partida.
/// Se toma el primer id no nulo; el flujo viejo conserva su comportamiento.
final activeMatchProvider = StreamProvider<Match?>((ref) {
  final matchId = ref.watch(
        matchmakingControllerProvider.select((s) => s.matchId),
      ) ??
      ref.watch(roomControllerProvider.select((s) => s.room?.matchId));
  if (matchId == null) return Stream.value(null);
  return ref.watch(matchRepositoryProvider).watchMatch(matchId);
});

final matchmakingControllerProvider =
    StateNotifierProvider<MatchmakingController, MatchmakingState>(
  (ref) => MatchmakingController(
    ref.watch(matchRepositoryProvider),
    ref,
  ),
);
