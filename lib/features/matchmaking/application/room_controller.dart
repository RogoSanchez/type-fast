import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../auth/domain/entities/user_profile.dart';
import '../../../core/utils/translation_dictionary.dart';
import '../domain/entities/game_mode.dart';
import '../domain/entities/room.dart';
import '../domain/entities/room_visibility.dart';
import '../domain/repositories/room_repository.dart';

/// Estado del flujo de salas persistentes (lobby pre-partida).
enum RoomStatus { idle, creating, joining, inLobby, starting, error }

/// Estado inmutable del [RoomController].
class RoomState {
  const RoomState({
    this.status = RoomStatus.idle,
    this.room,
    this.isHost = false,
    this.error,
  });

  final RoomStatus status;
  final Room? room;
  final bool isHost;
  final String? error;

  bool get inLobby => status == RoomStatus.inLobby;

  /// Copia el estado. Como en [MatchmakingState], [error] se reemplaza con lo
  /// que se pase (o se limpia si no se pasa), para que una transición de
  /// estado exitosa borre automáticamente errores anteriores.
  RoomState copyWith({
    RoomStatus? status,
    Room? room,
    bool? isHost,
    String? error,
  }) => RoomState(
    status: status ?? this.status,
    room: room ?? this.room,
    isHost: isHost ?? this.isHost,
    error: error,
  );
}

/// Flujo de salas del lobby.
///
/// Reemplaza al auto-matchmaking silencioso de [MatchmakingController] (que se
/// conserva sin tocar): aquí el jugador decide explícitamente crear una sala,
/// unirse por código de 4 caracteres o unirse a una sala pública, esperar en
/// el lobby y, si es host, iniciar la partida cuando todos estén listos.
///
/// El estado en vivo de la sala (jugadores, `ready`, `matchId`) NO se gestiona
/// aquí: lo expone [roomStreamProvider] y la UI lo observa con `watch`. Este
/// controlador solo dispara acciones y guarda el resultado inmediato de cada
/// una. Tampoco navega: cuando el host inicia la partida, la UI reacciona al
/// `matchId` que aparece en la sala y salta a `/sprint` o `/duel`.
class RoomController extends StateNotifier<RoomState> {
  RoomController(this._repo, this._ref) : super(const RoomState());

  final RoomRepository _repo;
  final Ref _ref;

  static const _noSessionMessage = 'Inicia sesión para jugar en línea';
  static const _genericErrorMessage = 'Algo salió mal. Inténtalo de nuevo.';
  static const _invalidCodeLengthMessage = 'Introduce el código de 4 caracteres';

  UserProfile? get _user => _ref.read(currentUserProvider).value;

  /// Avatar del usuario actual.
  ///
  /// `UserProfile` ya expone `avatarId` (tarea T12); el valor por defecto de
  /// [RoomPlayer] sigue siendo `'default'`, así que la migración es segura y
  /// no rompe a los usuarios sin avatar elegido.
  static String _avatarIdOf(UserProfile user) => user.avatarId;

  /// Suscripción al stream en vivo de la sala actual (ver [_syncLiveRoom]).
  ProviderSubscription<AsyncValue<Room?>>? _liveRoomSub;

  /// Replica el estado en vivo de la sala [roomId] en [RoomState.room].
  ///
  /// Sin esta sincronización, [RoomState.room] queda congelado en el snapshot
  /// de crear/unirse: `toggleReady` nunca vería el `ready` propio actualizado
  /// (no se podría desmarcar el "listo") y `startGame` nunca vería `allReady`
  /// ni a los jugadores que entran después (el host no podría iniciar la
  /// partida). El estado en vivo sigue viviendo en [roomStreamProvider] (fuente
  /// única para la UI); aquí solo se replica para que las acciones del
  /// controlador validen con datos actuales. Ajuste de coordinación de T11.
  void _syncLiveRoom(String roomId) {
    _liveRoomSub?.close();
    _liveRoomSub = _ref.listen<AsyncValue<Room?>>(roomStreamProvider(roomId), (
      previous,
      next,
    ) {
      final live = next.value;
      if (live == null) return; // la sala se borró: lo maneja la UI
      // Ignorar emisiones de una sala anterior (tras abandonar/crear otra).
      if (state.room?.id != roomId) return;
      // Auto-recuperación del host (Camino A): al reconectar tras una caída
      // breve, su sala llega en `paused`; el repositorio la restaura a lobby
      // (< 1 min) o la borra (> 1 min). Fire-and-forget: el siguiente evento del
      // stream reflejará el estado resultante.
      if (state.isHost && live.status == 'paused') {
        _repo.recoverHostRoom(roomId);
      }
      state = state.copyWith(room: live);
    });
  }

  /// Crea una sala nueva con el usuario actual como host.
  ///
  /// [maxPlayers] admite de 2 a N jugadores (por defecto 2, retrocompatible).
  /// [rounds] y [categories] solo aplican al modo basta (se ignoran en duel y
  /// sprint).
  Future<void> createRoom(
    GameMode mode, {
    int? maxPlayers,
    int? timerSeconds,
    RoomVisibility? visibility,
    TranslationDirection? direction,
    String? category,
    int? rounds,
    List<String>? categories,
  }) async {
    final user = _user;
    if (user == null) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _noSessionMessage,
      );
      return;
    }

    state = const RoomState(status: RoomStatus.creating);
    try {
      final room = await _repo.createRoom(
        hostId: user.id,
        hostName: user.displayName,
        avatarId: _avatarIdOf(user),
        mode: mode,
        maxPlayers: maxPlayers ?? 2,
        timerSeconds: timerSeconds ?? mode.defaultDuration,
        visibility: visibility ?? RoomVisibility.public,
        dictDirection: direction?.key,
        category: category,
        rounds: rounds,
        categories: categories,
      );
      state = RoomState(status: RoomStatus.inLobby, room: room, isHost: true);
      _syncLiveRoom(room.id);
      // Recordar la sala del host para recuperarla al reabrir la app tras una
      // caída breve de conexión (Camino A).
      await _ref.read(userPrefsRepositoryProvider).setLastHostedRoomId(room.id);
    } catch (_) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _genericErrorMessage,
      );
    }
  }

  /// Se une a una sala a través de su código de 4 caracteres.
  Future<void> joinByCode(String rawCode) async {
    final user = _user;
    if (user == null) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _noSessionMessage,
      );
      return;
    }

    // Normaliza igual que el código que muestra `RoomCodeBlock`; validar aquí
    // (y no en la pantalla) es lo que permite reutilizarlo desde cualquier
    // sitio que quiera unirse por código sin duplicar la regla.
    final code = rawCode.trim().toUpperCase();
    if (code.length != 4) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _invalidCodeLengthMessage,
      );
      return;
    }

    state = const RoomState(status: RoomStatus.joining);
    try {
      final room = await _repo.joinRoomByCode(
        code: code,
        uid: user.id,
        displayName: user.displayName,
        avatarId: _avatarIdOf(user),
      );
      if (room == null) {
        state = const RoomState(
          status: RoomStatus.error,
          error: 'Código no válido o sala llena/cerrada',
        );
        return;
      }
      state = RoomState(status: RoomStatus.inLobby, room: room, isHost: false);
      _syncLiveRoom(room.id);
    } catch (_) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _genericErrorMessage,
      );
    }
  }

  /// Se une a una sala pública desde el listado en vivo.
  ///
  /// [mode] es el modo del listado desde el que se navegó (el repositorio lo
  /// exige para validar dentro de la transacción que la sala sea de ese modo);
  /// si no se pasa, se intenta inferir de los listados públicos ya cargados.
  Future<void> joinPublic(String roomId, {GameMode? mode}) async {
    final user = _user;
    if (user == null) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _noSessionMessage,
      );
      return;
    }

    final resolvedMode = mode ?? _inferRoomMode(roomId);
    if (resolvedMode == null) {
      state = const RoomState(
        status: RoomStatus.error,
        error: 'No se pudo unir a la sala',
      );
      return;
    }

    state = const RoomState(status: RoomStatus.joining);
    try {
      final room = await _repo.joinRoom(
        roomId: roomId,
        uid: user.id,
        displayName: user.displayName,
        avatarId: _avatarIdOf(user),
        mode: resolvedMode,
      );
      if (room == null) {
        state = const RoomState(
          status: RoomStatus.error,
          error: 'La sala está llena o ya no admite jugadores',
        );
        return;
      }
      state = RoomState(status: RoomStatus.inLobby, room: room, isHost: false);
      _syncLiveRoom(room.id);
    } catch (_) {
      state = const RoomState(
        status: RoomStatus.error,
        error: _genericErrorMessage,
      );
    }
  }

  /// Entra de nuevo en una sala recuperada por el host (Camino A).
  ///
  /// El host reabre la app, acepta la notificación flotante de recuperación y
  /// la sala se restaura a `lobby`. Aquí solo se deja el controlador listo
  /// (estado `inLobby` + sincronización en vivo) para que las acciones del
  /// lobby (abandonar / iniciar partida) funcionen; la navegación a `/lobby`
  /// la hace la UI. El roomId guardado NO se limpia: la sala sigue siendo
  /// recuperable si el host vuelve a caer antes de iniciar la partida.
  Future<void> enterRecoveredRoom(Room room) async {
    state = RoomState(status: RoomStatus.inLobby, room: room, isHost: true);
    _syncLiveRoom(room.id);
  }

  /// Marca/desmarca el "listo" del jugador actual.
  ///
  /// El estado en vivo (incluido el propio `ready`) llega por
  /// [roomStreamProvider]; aquí solo se dispara la escritura y no se muta el
  /// estado local, para no desincronizar con Firebase.
  Future<void> toggleReady() async {
    final room = state.room;
    final uid = _user?.id;
    if (room == null || uid == null) return;
    final me = room.players[uid];
    if (me == null) return;

    try {
      await _repo.setReady(room.id, uid, !me.ready);
    } catch (_) {
      state = state.copyWith(error: _genericErrorMessage);
    }
  }

  /// Actualiza los ajustes de la sala. Solo el host.
  Future<void> updateSettings({
    int? maxPlayers,
    int? timerSeconds,
    RoomVisibility? visibility,
    TranslationDirection? direction,
    String? category,
    int? rounds,
    List<String>? categories,
  }) async {
    final room = state.room;
    if (room == null || !state.isHost) return;

    // No permitir bajar el cupo por debajo de los jugadores ya sentados.
    if (maxPlayers != null && maxPlayers < room.players.length) {
      state = state.copyWith(
        error: 'No puedes bajar el cupo por debajo de los jugadores en sala',
      );
      return;
    }

    try {
      await _repo.updateSettings(
        room.id,
        maxPlayers: maxPlayers,
        timerSeconds: timerSeconds,
        visibility: visibility,
        dictDirection: direction?.key,
        category: category,
        rounds: rounds,
        categories: categories,
      );
    } catch (_) {
      state = state.copyWith(error: _genericErrorMessage);
    }
  }

  /// El host inicia la partida: valida mínimo 2 jugadores y todos listos.
  ///
  /// No navega: la UI observa el `matchId` de la sala vía [roomStreamProvider]
  /// y salta a `/sprint` o `/duel` cuando aparezca (mismo mecanismo que el
  /// matchmaking actual).
  Future<void> startGame() async {
    final room = state.room;
    final uid = _user?.id;
    if (room == null || uid == null) return;
    if (!state.isHost) return;
    if (room.players.length < 2 || !room.allReady) {
      state = state.copyWith(
        error: 'Espera a que todos estén listos para empezar',
      );
      return;
    }

    try {
      final matchId = await _repo.startMatch(room.id);
      if (matchId == null) {
        state = state.copyWith(error: 'No se pudo iniciar la partida');
        return;
      }
      // La partida ya arrancó: la sala queda cerrada con matchId; ya no hay
      // que recuperarla al reabrir la app.
      await _ref.read(userPrefsRepositoryProvider).clearLastHostedRoomId();
      state = state.copyWith(status: RoomStatus.starting);
    } catch (_) {
      state = state.copyWith(error: _genericErrorMessage);
    }
  }

  /// Abandona la sala (si el host se va, la sala entera se borra en Firebase).
  Future<void> leaveRoom() async {
    final room = state.room;
    final uid = _user?.id;
    if (room == null || uid == null) return;

    try {
      await _repo.leaveRoom(room.id, uid);
    } catch (_) {
      // Si la escritura remota falla (p. ej. sin red), igualmente salimos del
      // lobby local: es la intención explícita del usuario.
    }
    // Si el host se va, ya no hay sala que recuperar al reabrir la app.
    await _ref.read(userPrefsRepositoryProvider).clearLastHostedRoomId();
    state = const RoomState(status: RoomStatus.idle);
    _liveRoomSub?.close();
    _liveRoomSub = null;
  }

  /// Devuelve el estado a idle (tras abandonar la sala o acabar la partida).
  Future<void> reset() async {
    state = const RoomState();
    // Al terminar la partida o volver al menú, la sala ya no se recupera.
    await _ref.read(userPrefsRepositoryProvider).clearLastHostedRoomId();
    _liveRoomSub?.close();
    _liveRoomSub = null;
  }

  @override
  void dispose() {
    _liveRoomSub?.close();
    super.dispose();
  }

  /// Busca el modo de una sala en los listados públicos ya cargados.
  GameMode? _inferRoomMode(String roomId) {
    for (final mode in GameMode.values) {
      final rooms = _ref.read(publicRoomsProvider(mode)).value;
      if (rooms != null && rooms.any((r) => r.id == roomId)) return mode;
    }
    return null;
  }
}

/// Controlador del flujo de salas.
final roomControllerProvider = StateNotifierProvider<RoomController, RoomState>(
  (ref) => RoomController(ref.watch(roomRepositoryProvider), ref),
);

/// Estado en vivo de una sala concreta (null si ya no existe). La UI del
/// lobby lo observa para reaccionar a jugadores, `ready`, ajustes y `matchId`.
final roomStreamProvider = StreamProvider.family<Room?, String>(
  (ref, roomId) => ref.watch(roomRepositoryProvider).watchRoom(roomId),
);

/// Listado en vivo de salas públicas del modo indicado que siguen abiertas.
final publicRoomsProvider = StreamProvider.family<List<Room>, GameMode>(
  (ref, mode) => ref.watch(roomRepositoryProvider).watchPublicRooms(mode),
);
