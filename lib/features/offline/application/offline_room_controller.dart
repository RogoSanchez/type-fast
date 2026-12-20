import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ranking.dart';
import '../../../core/utils/translation_dictionary.dart';
import '../../matchmaking/application/room_config.dart';
import '../../matchmaking/domain/entities/translation_round.dart';
import '../data/networking/lan_client.dart';
import '../data/networking/lan_host.dart';
import '../data/networking/lan_message.dart';
import '../data/networking/lan_permissions.dart';
import '../domain/entities/device_identity.dart';
import '../domain/entities/discovered_room.dart';
import '../domain/entities/lan_match_session.dart';
import '../domain/entities/lan_player.dart';
import '../domain/entities/lan_room.dart';
import 'offline_providers.dart';

/// Resultado del gate de permiso de red local (Android) que comparten
/// [OfflineRoomController.hostConfigured] (mDNS para anunciar) y
/// [OfflineRoomController.startScan] (mDNS para descubrir).
enum LanPermissionOutcome {
  /// El permiso estaba concedido (o no hacía falta): la acción siguió.
  granted,

  /// Android no concedió el permiso de red local.
  permissionDenied,
}

/// Fase del flujo offline de salas LAN.
enum OfflineRoomStatus {
  idle,
  startingHost,
  hosting,
  scanning,
  joining,
  inLobby,
  starting,
  playing,
  finished,
  error,
}

const _unset = _Unset();

class _Unset {
  const _Unset();
}

/// Estado del [OfflineRoomController].
class OfflineRoomState {
  const OfflineRoomState({
    this.status = OfflineRoomStatus.idle,
    this.isHost = false,
    this.mode,
    this.room,
    this.discoveredRooms = const [],
    this.matchSession,
    this.error,
    this.connectionLost = false,
    this.liveState = const {},
    this.gameResult,
    this.serverTime,
    this.bastaState,
  });

  final OfflineRoomStatus status;
  final bool isHost;
  final String? mode;
  final LanRoom? room;
  final List<LanDiscoveredRoom> discoveredRooms;
  final LanMatchSession? matchSession;
  final String? error;
  final bool connectionLost;
  final Map<String, Map<String, dynamic>> liveState;
  final Map<String, dynamic>? gameResult;
  final int? serverTime;
  final Map<String, dynamic>? bastaState;

  bool get inLobby => status == OfflineRoomStatus.inLobby;

  /// `true` cuando el host ya puede iniciar la partida: mínimo 2 jugadores y
  /// todos listos. Mismo umbral que la sala online (`Room.allReady`).
  bool get canStart =>
      (room?.allReady ?? false) && (room?.players.length ?? 0) >= 2;

  OfflineRoomState copyWith({
    OfflineRoomStatus? status,
    bool? isHost,
    String? mode,
    LanRoom? room,
    List<LanDiscoveredRoom>? discoveredRooms,
    LanMatchSession? matchSession,
    String? error,
    bool? connectionLost,
    Map<String, Map<String, dynamic>>? liveState,
    Object? gameResult = _unset,
    Object? serverTime = _unset,
    Object? bastaState = _unset,
  }) {
    return OfflineRoomState(
      status: status ?? this.status,
      isHost: isHost ?? this.isHost,
      mode: mode ?? this.mode,
      room: room ?? this.room,
      discoveredRooms: discoveredRooms ?? this.discoveredRooms,
      matchSession: matchSession ?? this.matchSession,
      error: error,
      connectionLost: connectionLost ?? this.connectionLost,
      liveState: liveState ?? this.liveState,
      gameResult: identical(gameResult, _unset)
          ? this.gameResult
          : gameResult as Map<String, dynamic>?,
      serverTime: identical(serverTime, _unset)
          ? this.serverTime
          : serverTime as int?,
      bastaState: identical(bastaState, _unset)
          ? this.bastaState
          : bastaState as Map<String, dynamic>?,
    );
  }
}

/// Orquesta el flujo de salas LAN de punta a punta usando el host (WebSocket +
/// mDNS) o el cliente (browse + connect), según el rol.
///
/// El host es el **nodo autoritativo**: valida joins/ready, construye y difunde
/// el snapshot `lobby` y siembra la partida con `kickoff`. El cliente solo
/// envía intenciones y aplica los snapshots que recibe.
class OfflineRoomController extends StateNotifier<OfflineRoomState> {
  OfflineRoomController(this._ref) : super(const OfflineRoomState());

  final Ref _ref;

  LanHost? _host;
  LanClient? _client;
  StreamSubscription<LanMessage>? _hostSub;
  StreamSubscription<LanMessage>? _clientSub;
  StreamSubscription<List<LanDiscoveredRoom>>? _scanSub;

  /// Mapa conexión → deviceId (para poder expulsar a un jugador al desconectar).
  final Map<String, String> _connToDevice = {};
  final Random _rand = Random();
  DateTime? _lastProgressSentAt;

  // ── F4: estado autoritativo de partida (solo host) ──
  final Map<String, Map<String, dynamic>> _playerSnapshots = {};
  Timer? _stateTicker;
  bool _stateDirty = false;
  // Basta LAN: respuestas por jugador (deviceId -> {category -> word})
  final Map<String, Map<String, String>> _bastaAnswers = {};
  // Basta LAN: puntajes de ronda (deviceId -> puntos ronda)
  final Map<String, int> _bastaPlayerScores = {};
  // Basta LAN: jugadores listos para avanzar
  final Set<String> _bastaReadySet = {};

  // ─────────────────────────────────────────────────────────────────────────
  // Host
  // ─────────────────────────────────────────────────────────────────────────

  Future<DeviceIdentity> _identity() =>
      _ref.read(deviceIdentityProvider.future);

  /// Como [_identity] pero con el nombre personalizado de [lanDisplayNameProvider]
  /// si el jugador lo escribió. Usar en lugar de [_identity] para el nombre visible.
  Future<DeviceIdentity> _lanIdentity() async {
    final base = await _identity();
    final customName = _ref.read(lanDisplayNameProvider);
    if (customName.isEmpty) return base;
    return base.copyWith(displayName: customName);
  }

  /// Hostea una sala LAN a partir de la configuración del editor.
  ///
  /// Concentra aquí el gate de permisos y el orden `reset()` → `hostRoom()`,
  /// que antes vivían en la pantalla. Devuelve
  /// [LanPermissionOutcome.permissionDenied] (sin tocar nada) si Android no
  /// concede el permiso de red local: la pantalla solo decide qué mensaje
  /// enseñar.
  Future<LanPermissionOutcome> hostConfigured(RoomConfigState cfg) async {
    if (!await LanPermissions.ensure()) {
      return LanPermissionOutcome.permissionDenied;
    }

    await reset();
    await hostRoom(
      mode: cfg.mode.name,
      maxPlayers: cfg.maxPlayers,
      timerSeconds: cfg.timerSeconds,
      // Sin opción pública/privada: la sala LAN siempre se anuncia por mDNS.
      visibility: 'public',
      dictDirection: cfg.directionForMode?.key ?? 'es-en',
      category: cfg.categoryForMode ?? '',
      rounds: cfg.roundsForMode ?? 5,
      categories: cfg.categoriesForMode ?? const [],
    );
    return LanPermissionOutcome.granted;
  }

  Future<void> hostRoom({
    required String mode,
    required int maxPlayers,
    required int timerSeconds,
    String visibility = 'public',
    String dictDirection = 'es-en',
    String category = '',
    int rounds = 5,
    List<String> categories = const [],
  }) async {
    try {
      final me = await _lanIdentity();
      await _teardown();
      state = OfflineRoomState(
        status: OfflineRoomStatus.startingHost,
        isHost: true,
        mode: mode,
      );

      final roomId = 'lan-${_randHex(8)}';
      final code = _randomCode();

      final host = LanHost();
      _host = host;
      _hostSub = host.events.listen(_handleHostEvent);
      await host.start(
        roomId: roomId,
        roomCode: code,
        hostName: me.displayName,
        mode: mode,
        maxPlayers: maxPlayers,
        timerSeconds: timerSeconds,
        visibility: visibility,
      );

      // room 1 jugador = el host, siempre ready.
      final room = LanRoom(
        id: roomId,
        code: code,
        hostDeviceId: me.deviceId,
        hostName: me.displayName,
        mode: mode,
        maxPlayers: maxPlayers,
        timerSeconds: timerSeconds,
        visibility: visibility,
        dictDirection: dictDirection,
        category: category,
        rounds: rounds,
        categories: categories,
        players: [
          LanPlayer(
            deviceId: me.deviceId,
            displayName: me.displayName,
            avatarId: me.avatarId,
            isHost: true,
            ready: true,
            joinedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        ],
      );
      state = state.copyWith(
        status: OfflineRoomStatus.hosting,
        room: room,
        isHost: true,
        error: null,
      );
    } catch (e) {
      await _teardown();
      state = OfflineRoomState(
        status: OfflineRoomStatus.error,
        error: 'No se pudo crear la sala: $e',
      );
    }
  }

  Future<void> _handleHostEvent(LanMessage event) async {
    final host = _host;
    if (host == null || !host.running) return;
    switch (event.type) {
      case '__peer_connected':
        break; // esperamos el 'hello' del cliente
      case '__peer_disconnected':
        final deviceId = _connToDevice.remove(event.connId ?? '');
        if (deviceId != null) {
          // Si está en partida, marcar como abandonado y difundir player_left
          if (state.status == OfflineRoomStatus.playing ||
              state.status == OfflineRoomStatus.starting) {
            _handleHostPlayerLeft(deviceId);
          } else {
            _removePlayer(deviceId);
          }
        }
        break;
      case 'hello':
        final connId = event.connId;
        final data = event.data;
        if (connId == null) break;
        final deviceId = data['deviceId'] as String? ?? '';
        if (deviceId.isEmpty) break;
        _connToDevice[connId] = deviceId;
        _addOrRejectPlayer(
          deviceId,
          displayName: data['displayName'] as String? ?? 'Jugador',
          avatarId: data['avatarId'] as String? ?? 'default',
        );
        // Si hay partida en curso, reenviar kickoff + último state al reconectado
        if (state.matchSession != null &&
            (state.status == OfflineRoomStatus.playing ||
                state.status == OfflineRoomStatus.starting)) {
          final session = state.matchSession!;
          host.sendTo(
            connId,
            LanMessage(
              type: 'kickoff',
              data: {'session': session.toJson(), 'room': state.room?.toJson()},
            ),
          );
          if (_playerSnapshots.isNotEmpty) {
            host.sendTo(
              connId,
              LanMessage(
                type: 'state',
                data: {
                  'matchId': session.matchId,
                  'serverTimestamp': DateTime.now().millisecondsSinceEpoch,
                  'players': Map<String, dynamic>.from(_playerSnapshots),
                },
              ),
            );
          }
        }
        break;
      case 'ready':
        final deviceId = event.data['deviceId'] as String? ?? '';
        final ready = event.data['ready'] as bool? ?? false;
        _updateReady(deviceId, ready);
        break;
      case 'leave':
        final deviceId = event.data['deviceId'] as String? ?? '';
        if (state.status == OfflineRoomStatus.playing ||
            state.status == OfflineRoomStatus.starting) {
          _handleHostPlayerLeft(deviceId);
        } else {
          _removePlayer(deviceId);
        }
        break;
      case 'progress':
        _handleHostProgress(event.data);
        break;
      case 'finish':
        _handleHostFinish(event.data);
        break;
      case 'quit':
        final deviceId = event.data['deviceId'] as String? ?? '';
        _handleHostPlayerLeft(deviceId);
        break;
      // ── Basta LAN ──
      case 'letter_seed':
      case 'letter':
      case 'basta_phase':
        // Re-difundir a todos y reflejar en bastaState
        state = state.copyWith(
          bastaState: Map<String, dynamic>.from(event.data),
        );
        await host.broadcast(LanMessage(type: event.type, data: event.data));
        break;
      case 'basta_stop':
        {
          final deviceId =
              event.data['deviceId'] as String? ?? event.connId ?? '';
          final answersRaw = event.data['answers'];
          if (answersRaw is Map) {
            _bastaAnswers[deviceId] = Map<String, String>.from(
              answersRaw.map((k, v) => MapEntry(k.toString(), v.toString())),
            );
          } else if (event.data['answersByPlayer'] is Map) {
            // ya viene agregado
            final agg = event.data['answersByPlayer'] as Map;
            agg.forEach((k, v) {
              if (v is Map) {
                _bastaAnswers[k.toString()] = Map<String, String>.from(
                  v.map((a, b) => MapEntry(a.toString(), b.toString())),
                );
              }
            });
          }
          final payload = {
            'phase': 'correcting',
            'answersByPlayer': Map<String, dynamic>.from(
              _bastaAnswers.map(
                (k, v) => MapEntry(k, Map<String, dynamic>.from(v)),
              ),
            ),
            'letter': state.bastaState?['letter'] ?? '',
          };
          state = state.copyWith(bastaState: payload);
          await host.broadcast(LanMessage(type: 'basta_phase', data: payload));
        }
        break;
      case 'basta_veto':
        // Re-difundir y reflejar
        {
          final merged = {
            ...?state.bastaState,
            ...Map<String, dynamic>.from(event.data),
          };
          state = state.copyWith(bastaState: merged);
          await host.broadcast(
            LanMessage(type: 'basta_veto', data: event.data),
          );
          await host.broadcast(LanMessage(type: 'basta_phase', data: merged));
        }
        break;
      case 'basta_correct':
        {
          final deviceId =
              event.data['deviceId'] as String? ?? event.connId ?? '';
          final playerScore = (event.data['playerScore'] as num?)?.toInt() ?? 0;
          if (deviceId.isNotEmpty) {
            _bastaPlayerScores[deviceId] = playerScore;
          }
          final correctedList = _bastaPlayerScores.keys.toList();
          // `event.data` trae la bandera cruda del cliente ('corrected': true,
          // bool) bajo la MISMA clave que la lista autoritativa recién
          // calculada: debe ir primero para que la lista gane.
          final merged = {
            ...?state.bastaState,
            ...Map<String, dynamic>.from(event.data),
            'corrected': correctedList,
            'playerScores': Map<String, int>.from(_bastaPlayerScores),
          };
          state = state.copyWith(bastaState: merged);
          await host.broadcast(
            LanMessage(type: 'basta_correct', data: event.data),
          );
          await host.broadcast(LanMessage(type: 'basta_phase', data: merged));
        }
        break;
      case 'basta_ready':
        {
          final deviceId =
              event.data['deviceId'] as String? ?? event.connId ?? '';
          if (deviceId.isNotEmpty) _bastaReadySet.add(deviceId);
          final readyList = _bastaReadySet.toList();
          // `event.data` trae la bandera cruda del cliente ('ready': true,
          // bool) bajo la MISMA clave que la lista autoritativa recién
          // calculada: debe ir primero para que la lista gane.
          final merged = {
            ...?state.bastaState,
            ...Map<String, dynamic>.from(event.data),
            'ready': readyList,
          };
          state = state.copyWith(bastaState: merged);
          await host.broadcast(
            LanMessage(type: 'basta_ready', data: event.data),
          );
          await host.broadcast(LanMessage(type: 'basta_phase', data: merged));
        }
        break;
      case 'basta_next':
        // Re-difundir, reflejar y limpiar contadores de ronda
        {
          final merged = {
            ...?state.bastaState,
            ...Map<String, dynamic>.from(event.data),
          };
          _bastaPlayerScores.clear();
          _bastaReadySet.clear();
          state = state.copyWith(bastaState: merged);
          await host.broadcast(
            LanMessage(type: 'basta_next', data: event.data),
          );
          await host.broadcast(LanMessage(type: 'basta_phase', data: merged));
        }
        break;
      case 'basta_result':
        // Re-difundir y reflejar
        {
          final merged = {
            ...?state.bastaState,
            ...Map<String, dynamic>.from(event.data),
          };
          state = state.copyWith(bastaState: merged);
          await host.broadcast(
            LanMessage(type: 'basta_result', data: event.data),
          );
          await host.broadcast(LanMessage(type: 'basta_phase', data: merged));
        }
        break;
    }
  }

  void _handleHostProgress(Map<String, dynamic> data) {
    final host = _host;
    if (host == null) return;
    final matchId =
        data['matchId'] as String? ?? state.matchSession?.matchId ?? '';
    if (matchId.isEmpty || matchId != state.matchSession?.matchId) return;
    final deviceId = data['deviceId'] as String? ?? '';
    if (deviceId.isEmpty) return;
    // Validar que pertenece a la sala
    if (state.room != null &&
        !state.room!.players.any((p) => p.deviceId == deviceId)) {
      return;
    }
    final progress =
        (data['progress'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.0;
    final snapshot = Map<String, dynamic>.from(data);
    snapshot['progress'] = progress;
    snapshot['lastUpdate'] = DateTime.now().millisecondsSinceEpoch;
    _playerSnapshots[deviceId] = snapshot;
    _stateDirty = true;
    // También reflejar en liveState local del host para su UI
    state = state.copyWith(
      liveState: Map<String, Map<String, dynamic>>.from(_playerSnapshots),
      serverTime: DateTime.now().millisecondsSinceEpoch,
    );
  }

  void _handleHostFinish(Map<String, dynamic> data) {
    final matchId =
        data['matchId'] as String? ?? state.matchSession?.matchId ?? '';
    if (matchId.isEmpty || matchId != state.matchSession?.matchId) return;
    final deviceId = data['deviceId'] as String? ?? '';
    if (deviceId.isEmpty) return;
    final snapshot = Map<String, dynamic>.from(data);
    snapshot['finished'] = true;
    snapshot['progress'] =
        (snapshot['progress'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 1.0;
    snapshot['lastUpdate'] = DateTime.now().millisecondsSinceEpoch;
    _playerSnapshots[deviceId] = snapshot;
    _stateDirty = true;
    state = state.copyWith(
      liveState: Map<String, Map<String, dynamic>>.from(_playerSnapshots),
    );
    _checkAllFinished();
  }

  void _handleHostPlayerLeft(String deviceId) {
    final host = _host;
    if (host == null) return;
    // Marcar como finished/abandoned para el podio
    if (_playerSnapshots.containsKey(deviceId)) {
      _playerSnapshots[deviceId] = {
        ..._playerSnapshots[deviceId]!,
        'finished': true,
        'left': true,
        'progress': _playerSnapshots[deviceId]!['progress'] ?? 0.0,
      };
    } else {
      _playerSnapshots[deviceId] = {
        'deviceId': deviceId,
        'finished': true,
        'left': true,
        'progress': 0.0,
        'score': 0,
        'wpm': 0.0,
      };
    }
    _stateDirty = true;
    // Difundir player_left
    final matchId = state.matchSession?.matchId ?? '';
    host.broadcast(
      LanMessage(
        type: 'player_left',
        data: {
          'deviceId': deviceId,
          'matchId': matchId,
          'remainingPlayers': _playerSnapshots.keys
              .where((k) => _playerSnapshots[k]!['left'] != true)
              .toList(),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      ),
    );
    _checkAllFinished();
  }

  Future<void> _broadcastState() async {
    final host = _host;
    if (host == null || !host.running) return;
    if (!_stateDirty && state.status != OfflineRoomStatus.playing) return;
    final matchId = state.matchSession?.matchId ?? '';
    if (matchId.isEmpty) return;
    _stateDirty = false;
    await host.broadcast(
      LanMessage(
        type: 'state',
        data: {
          'matchId': matchId,
          'serverTimestamp': DateTime.now().millisecondsSinceEpoch,
          'players': Map<String, dynamic>.from(_playerSnapshots),
          'phase': state.status == OfflineRoomStatus.finished
              ? 'finished'
              : 'playing',
        },
      ),
    );
  }

  void _startStateTicker() {
    _stateTicker?.cancel();
    _stateTicker = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _broadcastState(),
    );
  }

  void _stopStateTicker() {
    _stateTicker?.cancel();
    _stateTicker = null;
  }

  void _checkAllFinished() {
    if (state.matchSession == null) return;
    final matchId = state.matchSession!.matchId;
    final roomPlayers = state.room?.players ?? [];
    if (roomPlayers.isEmpty) return;
    final allDone = roomPlayers.every((p) {
      final snap = _playerSnapshots[p.deviceId];
      return snap != null && snap['finished'] == true;
    });
    if (!allDone) {
      // También forzar broadcast inmediato
      _stateDirty = true;
      _broadcastState();
      return;
    }
    // Todos terminaron → calcular podio. Si el primer puesto queda empatado
    // tras score → WPM → errores, no hay ganador único (empate).
    final rank = rankWithTiebreak<MapEntry<String, Map<String, dynamic>>>(
      _playerSnapshots.entries.toList(),
      (a, b) {
        final sa = (a.value['score'] as num?)?.toInt() ?? 0;
        final sb = (b.value['score'] as num?)?.toInt() ?? 0;
        if (sb != sa) return sb.compareTo(sa);
        final wa = (a.value['wpm'] as num?)?.toDouble() ?? 0;
        final wb = (b.value['wpm'] as num?)?.toDouble() ?? 0;
        if (wb != wa) return wb.compareTo(wa);
        final ea = (a.value['errors'] as num?)?.toInt() ?? 999;
        final eb = (b.value['errors'] as num?)?.toInt() ?? 999;
        return ea.compareTo(eb);
      },
    );
    final sorted = rank.ranked;
    final winnerId = sorted.isEmpty || rank.isDraw ? null : sorted.first.key;
    final winnerIds = sorted.isEmpty
        ? const <String>[]
        : rank.isDraw
        ? sorted
              .where((e) => e.value['score'] == sorted.first.value['score'])
              .map((e) => e.key)
              .toList()
        : [sorted.first.key];
    String? winnerName;
    if (winnerId != null) {
      try {
        winnerName = roomPlayers
            .where((p) => p.deviceId == winnerId)
            .map((p) => p.displayName)
            .first;
      } catch (_) {
        winnerName = winnerId;
      }
    }
    final finalScores = <String, int>{};
    final finalStats = <String, dynamic>{};
    for (final e in _playerSnapshots.entries) {
      finalScores[e.key] = (e.value['score'] as num?)?.toInt() ?? 0;
      finalStats[e.key] = Map<String, dynamic>.from(e.value);
    }
    final result = {
      'matchId': matchId,
      'winnerId': winnerId,
      'winnerIds': winnerIds,
      'winnerName': winnerName,
      'reason': 'all_finished',
      'finalScores': finalScores,
      'finalStats': finalStats,
      'serverTimestamp': DateTime.now().millisecondsSinceEpoch,
    };
    state = state.copyWith(
      gameResult: result,
      status: OfflineRoomStatus.finished,
      liveState: Map<String, Map<String, dynamic>>.from(_playerSnapshots),
    );
    _stopStateTicker();
    _host?.broadcast(LanMessage(type: 'result', data: result));
  }

  void _addOrRejectPlayer(
    String deviceId, {
    required String displayName,
    required String avatarId,
  }) {
    var room = state.room;
    if (room == null) return;

    final existingIndex = room.players.indexWhere(
      (p) => p.deviceId == deviceId,
    );
    // Rejoom: ya estaba dentro, solo confirmar con el snapshot actual.
    if (existingIndex >= 0) {
      _broadcastLobby();
      return;
    }
    if (room.isFull) {
      _broadcastLobby(); // avisa con el snapshot lleno
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final players = [
      ...room.players,
      LanPlayer(
        deviceId: deviceId,
        displayName: displayName,
        avatarId: avatarId,
        isHost: false,
        ready: false,
        joinedAt: now,
      ),
    ];
    _mutateRoom(room.copyWith(players: players));
    _broadcastLobby();
  }

  void _updateReady(String deviceId, bool ready) {
    final room = state.room;
    if (room == null) return;
    final players = room.players
        .map((p) => p.deviceId == deviceId ? p.copyWith(ready: ready) : p)
        .toList();
    _mutateRoom(room.copyWith(players: players));
    _broadcastLobby();
  }

  void _removePlayer(String deviceId) {
    final room = state.room;
    if (room == null) return;
    final players = room.players.where((p) => p.deviceId != deviceId).toList();
    _mutateRoom(room.copyWith(players: players));
    _broadcastLobby();
  }

  void _mutateRoom(LanRoom room) {
    state = state.copyWith(room: room, error: null);
  }

  Future<void> _broadcastLobby() async {
    final host = _host;
    final room = state.room;
    if (host == null || room == null) return;
    await host.broadcast(
      LanMessage(type: 'lobby', data: {'room': room.toJson()}),
    );
  }

  /// El HOST inicia la partida: valida mínimo 2 y todos listos; siembra la
  /// sesión y la difunde en `kickoff` a todos.
  Future<void> startGame() async {
    final host = _host;
    final room = state.room;
    if (host == null || room == null || !state.isHost) return;
    if (room.players.length < 2 || !room.allReady) {
      state = state.copyWith(
        error: 'Espera a que todos estén listos para empezar',
      );
      return;
    }

    final matchId = 'm-${_randHex(8)}';
    List<String> wordList = const [];
    if (room.mode == 'sprint') {
      wordList = await _ref.read(wordBankProvider).randomWords(60);
    }
    List<Map<String, dynamic>> duelRounds = const [];
    if (room.mode == 'duel') {
      // Generar las rondas una sola vez en el host para que todos los
      // dispositivos jueguen exactamente la misma secuencia de palabras.
      try {
        final dict = _ref.read(translationDictionaryProvider);
        final direction = TranslationDirection.fromKey(room.dictDirection);
        final category = room.category.isEmpty ? null : room.category;
        final questions = await dict.randomQuestions(
          direction,
          category: category,
          count: 26,
        );
        duelRounds = questions
            .map(
              (q) => TranslationRound(
                prompt: q.prompt,
                answers: q.answers,
                category: q.category,
              ).toJson(),
            )
            .toList();
      } catch (_) {}
    }
    final session = LanMatchSession(
      matchId: matchId,
      mode: room.mode,
      durationSeconds: room.timerSeconds,
      wordList: wordList,
      dictDirection: room.dictDirection,
      category: room.category,
      rounds: room.rounds,
      categories: room.categories,
      duelRounds: duelRounds,
    );

    _mutateRoom(room.copyWith(status: 'starting', matchId: matchId));
    state = state.copyWith(
      status: OfflineRoomStatus.starting,
      matchSession: session,
      isHost: true,
      // Limpiar resultado anterior (bug: JUGAR DE NUEVO sin esto volvía al podio)
      gameResult: null,
      liveState: const {},
      bastaState: null,
    );
    // F4: inicializar snapshots y ticker para state agregado
    _playerSnapshots.clear();
    _bastaAnswers.clear();
    _bastaPlayerScores.clear();
    _bastaReadySet.clear();
    final me = await _lanIdentity();
    _playerSnapshots[me.deviceId] = {
      'deviceId': me.deviceId,
      'displayName': me.displayName,
      'progress': 0.0,
      'currentIndex': 0,
      'wpm': 0.0,
      'score': 0,
      'errors': 0,
      'finished': false,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    _stateDirty = true;
    _startStateTicker();
    // Sincronización por timestamp futuro (igual que Basta online): todos
    // arrancan en el mismo instante absoluto con un pequeño retraso perceptible
    // que absorbe la latencia. Incluye `startAt` en el kickoff.
    const kLanGameStartDelay = Duration(milliseconds: 900);
    final startAt =
        DateTime.now().millisecondsSinceEpoch +
        kLanGameStartDelay.inMilliseconds;
    // Programa el paso a playing en el instante programado, no al recibir
    final waitMs = startAt - DateTime.now().millisecondsSinceEpoch;
    Future<void>.delayed(Duration(milliseconds: waitMs > 0 ? waitMs : 0), () {
      if (state.matchSession?.matchId == matchId &&
          state.status == OfflineRoomStatus.starting) {
        state = state.copyWith(status: OfflineRoomStatus.playing);
      }
    });
    await host.broadcast(
      LanMessage(
        type: 'kickoff',
        data: {
          'session': session.toJson(),
          'room': room.copyWith(status: 'starting', matchId: matchId).toJson(),
          'startAt': startAt,
        },
      ),
    );
  }

  /// Host reporta su progreso local (llamado desde la UI de juego del host)
  Future<void> hostReportProgress(Map<String, dynamic> snapshot) async {
    if (!state.isHost || state.matchSession == null) return;
    final me = await _lanIdentity();
    final data = {
      'deviceId': me.deviceId,
      'matchId': state.matchSession!.matchId,
      ...snapshot,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    _handleHostProgress(data);
  }

  Future<void> hostReportFinish(Map<String, dynamic> snapshot) async {
    if (!state.isHost || state.matchSession == null) return;
    final me = await _lanIdentity();
    final data = {
      'deviceId': me.deviceId,
      'matchId': state.matchSession!.matchId,
      ...snapshot,
      'finished': true,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'finishTimestamp': DateTime.now().millisecondsSinceEpoch,
    };
    _handleHostFinish(data);
  }

  /// Host difunde evento Basta LAN (letter/phase/etc.) a todos
  Future<void> hostBastaBroadcast(
    String type,
    Map<String, dynamic> data,
  ) async {
    final host = _host;
    if (host == null || !state.isHost) return;
    if (type == 'basta_next') {
      // El host avanza de ronda por esta ruta (nunca por el mensaje
      // 'basta_next' de _handleHostMessage, que solo procesaría un envío de
      // cliente que nunca ocurre): limpiar aquí las respuestas/puntos/listos
      // de la ronda que termina para que no se arrastren a la ronda nueva.
      _bastaAnswers.clear();
      _bastaPlayerScores.clear();
      _bastaReadySet.clear();
    }
    final matchId =
        state.matchSession?.matchId ?? data['matchId'] as String? ?? '';
    final payload = {'matchId': matchId, ...data};
    await host.broadcast(LanMessage(type: type, data: payload));
    // Reflejar localmente en bastaState para que el host también actualice su UI
    final merged = {...?state.bastaState, ...payload};
    if (type == 'result') {
      // El host no recibe su propio broadcast: sin esto `gameResult` quedaba en
      // `null` solo en el host y el gate de navegación al podio final
      // (`state.finished && gameResult != null`, en `BastaScreen`) nunca se
      // cumplía — se quedaba atorado en el podio de ronda mientras los clientes
      // sí salían. Simétrico a lo que hace `_handleHostFinish` en sprint/duelo.
      state = state.copyWith(
        bastaState: merged,
        gameResult: payload,
        status: OfflineRoomStatus.finished,
      );
      return;
    }
    state = state.copyWith(bastaState: merged);
  }

  /// Host guarda sus propias respuestas de basta y difunde a todos.
  Future<void> hostRememberBastaAnswers(Map<String, String> answers) async {
    if (!state.isHost) return;
    final me = await _lanIdentity();
    _bastaAnswers[me.deviceId] = Map<String, String>.from(answers);
    final payload = {
      'phase': 'correcting',
      'answersByPlayer': Map<String, dynamic>.from(
        _bastaAnswers.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v))),
      ),
      'letter': state.bastaState?['letter'] ?? '',
    };
    state = state.copyWith(bastaState: payload);
    final host = _host;
    if (host != null) {
      await host.broadcast(LanMessage(type: 'basta_phase', data: payload));
    }
  }

  /// Cliente envía evento Basta LAN al host
  Future<void> sendBasta(String type, Map<String, dynamic> data) async {
    final client = _client;
    if (client == null || !client.connected) return;
    final me = await _lanIdentity();
    final matchId =
        state.matchSession?.matchId ?? data['matchId'] as String? ?? '';
    final payload = {
      'deviceId': me.deviceId,
      'matchId': matchId,
      ...data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await client.send(LanMessage(type: type, data: payload));
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Cliente
  // ─────────────────────────────────────────────────────────────────────────

  /// Empieza a buscar salas en la red local.
  ///
  /// Devuelve [LanPermissionOutcome.permissionDenied] (sin tocar nada) si
  /// Android no concede el permiso de red local: la pantalla solo decide qué
  /// mensaje enseñar. Reutiliza el mismo enum que [hostConfigured]: es el
  /// mismo gate.
  Future<LanPermissionOutcome> startScan() async {
    if (!await LanPermissions.ensure()) {
      return LanPermissionOutcome.permissionDenied;
    }

    await _teardown();
    state = OfflineRoomState(
      status: OfflineRoomStatus.scanning,
      discoveredRooms: const [],
    );
    final client = LanClient();
    _client = client;
    try {
      final stream = await client.startScan();
      _scanSub = stream.listen((rooms) {
        state = state.copyWith(discoveredRooms: rooms);
      });
    } catch (e) {
      state = state.copyWith(
        status: OfflineRoomStatus.error,
        error: 'No se pudo escanear la red: $e',
      );
    }
    return LanPermissionOutcome.granted;
  }

  /// Se une a una sala descubierta.
  Future<void> join(LanDiscoveredRoom discovered) async {
    // Validación temprana: sin host/port no se puede conectar (bug anterior: host="" / port=0)
    if (discovered.host.isEmpty || discovered.port == 0) {
      state = state.copyWith(
        status: OfflineRoomStatus.error,
        error: 'Sala sin dirección válida (host vacío)',
      );
      return;
    }
    try {
      final me = await _lanIdentity();
      // No usar _teardown() completo aquí porque ya tenemos la dirección
      // resuelta en `discovered`; solo cancelamos el escaneo y cualquier
      // cliente/host previo sin perder el estado de `discoveredRooms`.
      await _scanSub?.cancel();
      _scanSub = null;
      await _clientSub?.cancel();
      _clientSub = null;
      if (_client != null) {
        await _client!.disconnect();
        _client = null;
      }
      if (_host != null) {
        await _hostSub?.cancel();
        _hostSub = null;
        await _host!.stop();
        _host = null;
      }
      _connToDevice.clear();

      state = state.copyWith(status: OfflineRoomStatus.joining, error: null);
      final client = LanClient();
      _client = client;
      _clientSub = client.messages.listen(_handleClientMessage);
      await client.connect(
        discovered.host,
        discovered.port,
        helloData: {
          'deviceId': me.deviceId,
          'displayName': me.displayName,
          'avatarId': me.avatarId,
          'mode': discovered.mode,
        },
      );
    } catch (e) {
      state = state.copyWith(
        status: OfflineRoomStatus.error,
        error: 'No se pudo conectar: $e',
      );
    }
  }

  void _handleClientMessage(LanMessage message) {
    switch (message.type) {
      case 'lobby':
        final roomJson = message.data['room'];
        if (roomJson is Map) {
          final room = LanRoom.fromJson(Map<String, dynamic>.from(roomJson));
          _mutateRoom(room);
          if (room.status != 'starting') {
            state = state.copyWith(
              status: OfflineRoomStatus.inLobby,
              isHost: false,
              error: null,
            );
          }
        }
        break;
      case 'kickoff':
        final s = message.data['session'];
        final roomJson = message.data['room'];
        final kickoffStartAt = message.data['startAt'] as int?;
        if (s is Map) {
          final session = LanMatchSession.fromJson(
            Map<String, dynamic>.from(s),
          );
          state = state.copyWith(
            status: OfflineRoomStatus.starting,
            matchSession: session,
            error: null,
            // Limpiar resultado anterior (bug JUGAR DE NUEVO)
            gameResult: null,
            liveState: const {},
            bastaState: null,
          );
          // Programa el arranque en el instante futuro difundido por el host
          if (kickoffStartAt != null && kickoffStartAt > 0) {
            final wait = kickoffStartAt - DateTime.now().millisecondsSinceEpoch;
            Future<void>.delayed(
              Duration(milliseconds: wait > 0 ? wait : 0),
              () {
                if (state.matchSession?.matchId == session.matchId &&
                    state.status == OfflineRoomStatus.starting) {
                  state = state.copyWith(status: OfflineRoomStatus.playing);
                }
              },
            );
          }
        }
        if (roomJson is Map) {
          _mutateRoom(LanRoom.fromJson(Map<String, dynamic>.from(roomJson)));
        }
        break;
      case 'state':
        final playersRaw = message.data['players'];
        if (playersRaw is Map) {
          final players = <String, Map<String, dynamic>>{};
          playersRaw.forEach((k, v) {
            if (v is Map) players[k.toString()] = Map<String, dynamic>.from(v);
          });
          final st =
              message.data['serverTimestamp'] ??
              message.data['serverTime'] ??
              message.data['timestamp'];
          state = state.copyWith(
            liveState: players,
            serverTime: (st as num?)?.toInt(),
          );
          // El paso a `playing` ya está programado por `startAt` del kickoff;
          // no forzar aquí para no romper la sincronía (esperar al timer).
        }
        break;
      case 'result':
        state = state.copyWith(
          gameResult: Map<String, dynamic>.from(message.data),
          status: OfflineRoomStatus.finished,
        );
        break;
      case 'countdown_sync':
        final st = message.data['serverTimestamp'] ?? message.data['startAt'];
        if (st != null) {
          state = state.copyWith(serverTime: (st as num).toInt());
        }
        break;
      case 'player_left':
        final leftId = message.data['deviceId'] as String?;
        if (leftId != null && state.liveState.containsKey(leftId)) {
          final updated = Map<String, Map<String, dynamic>>.from(
            state.liveState,
          );
          updated.remove(leftId);
          state = state.copyWith(liveState: updated);
        }
        break;
      case 'letter_seed':
      case 'letter':
      case 'basta_phase':
        // Snapshots completos: reemplazan el estado basta.
        state = state.copyWith(
          bastaState: Map<String, dynamic>.from(message.data),
        );
        break;
      case 'basta_stop':
      case 'basta_veto':
      case 'basta_correct':
      case 'basta_ready':
      case 'basta_next':
      case 'basta_result':
        // Eventos parciales: MERGE sobre el snapshot existente. Reemplazar
        // aquí borraba `answersByPlayer`/`letter` y hacía desaparecer las
        // palabras del rival en la corrección (bug de vetos en offline).
        final mergedClient = {
          ...?state.bastaState,
          ...Map<String, dynamic>.from(message.data),
        };
        state = state.copyWith(bastaState: mergedClient);
        break;
      case '__disconnected':
        state = state.copyWith(
          connectionLost: true,
          status: OfflineRoomStatus.error,
        );
        break;
    }
  }

  /// Marca/desmarca "listo" del cliente (envía intención al host).
  Future<void> toggleReady() async {
    final client = _client;
    final identity = await _lanIdentity();
    if (client == null || !client.connected) return;
    final me = state.room?.players.where(
      (p) => p.deviceId == identity.deviceId,
    );
    final current = me == null || me.isEmpty ? false : me.first.ready;
    await client.send(
      LanMessage(
        type: 'ready',
        data: {'deviceId': identity.deviceId, 'ready': !current},
      ),
    );
  }

  Future<void> sendProgress(Map<String, dynamic> snapshot) async {
    final client = _client;
    if (client == null || !client.connected) return;
    final finished = snapshot['finished'] == true;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!finished &&
        _lastProgressSentAt != null &&
        now - _lastProgressSentAt!.millisecondsSinceEpoch < 900) {
      return;
    }
    _lastProgressSentAt = DateTime.fromMillisecondsSinceEpoch(now);
    final me = await _lanIdentity();
    final matchId =
        state.matchSession?.matchId ?? snapshot['matchId'] as String? ?? '';
    final data = <String, dynamic>{
      'deviceId': me.deviceId,
      'matchId': matchId,
      ...snapshot,
      'timestamp': now,
    };
    await client.send(LanMessage(type: 'progress', data: data));
  }

  Future<void> sendFinish(Map<String, dynamic> snapshot) async {
    final client = _client;
    if (client == null || !client.connected) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastProgressSentAt = DateTime.fromMillisecondsSinceEpoch(now);
    final me = await _lanIdentity();
    final matchId =
        state.matchSession?.matchId ?? snapshot['matchId'] as String? ?? '';
    final data = <String, dynamic>{
      'deviceId': me.deviceId,
      'matchId': matchId,
      ...snapshot,
      'finished': true,
      'timestamp': now,
      'finishTimestamp': snapshot['finishTimestamp'] ?? now,
    };
    await client.send(LanMessage(type: 'finish', data: data));
  }

  Future<void> sendQuit() async {
    final client = _client;
    if (client != null && client.connected) {
      final me = await _lanIdentity();
      final matchId = state.matchSession?.matchId ?? '';
      await client.send(
        LanMessage(
          type: 'quit',
          data: {
            'deviceId': me.deviceId,
            'matchId': matchId,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
          },
        ),
      );
    }
    await _teardown();
    state = const OfflineRoomState(status: OfflineRoomStatus.idle);
  }

  /// Abandona la sala (cliente). El host simplemente se para.
  Future<void> leave() async {
    final client = _client;
    if (client != null && client.connected) {
      final id = await _lanIdentity();
      await client.send(
        LanMessage(type: 'leave', data: {'deviceId': id.deviceId}),
      );
    }
    await _teardown();
    state = const OfflineRoomState(status: OfflineRoomStatus.idle);
  }

  Future<void> reset() async {
    await _teardown();
    state = const OfflineRoomState();
  }

  Future<void> _teardown() async {
    _stopStateTicker();
    _playerSnapshots.clear();
    _bastaAnswers.clear();
    _bastaPlayerScores.clear();
    _bastaReadySet.clear();
    _stateDirty = false;
    await _hostSub?.cancel();
    _hostSub = null;
    await _clientSub?.cancel();
    _clientSub = null;
    await _scanSub?.cancel();
    _scanSub = null;
    final host = _host;
    _host = null;
    if (host != null) await host.stop();
    final client = _client;
    _client = null;
    if (client != null) await client.disconnect();
    _connToDevice.clear();
    _lastProgressSentAt = null;
    // `dispose()` lanza este teardown sin esperarlo, así que tras los `await`
    // de arriba el notifier ya puede estar destruido: tocar `state` entonces
    // lanza "Tried to use OfflineRoomController after `dispose` was called".
    if (!mounted) return;
    if (state.liveState.isNotEmpty ||
        state.gameResult != null ||
        state.serverTime != null ||
        state.bastaState != null) {
      state = state.copyWith(
        liveState: const {},
        gameResult: null,
        serverTime: null,
        bastaState: null,
      );
    }
  }

  bool get isHost => state.isHost;

  bool get isHostSync => state.isHost;

  Future<DeviceIdentity> getDeviceIdentity() => _identity();

  @override
  void dispose() {
    _teardown();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────

  String _randomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(4, (_) => chars[_rand.nextInt(chars.length)]).join();
  }

  String _randHex(int n) {
    return List.generate(n, (_) => _rand.nextInt(16).toRadixString(16)).join();
  }
}

/// Estado de la sala LAN (hosting/scanning/joining/lobby).
final offlineRoomControllerProvider =
    StateNotifierProvider<OfflineRoomController, OfflineRoomState>(
      (ref) => OfflineRoomController(ref),
    );
