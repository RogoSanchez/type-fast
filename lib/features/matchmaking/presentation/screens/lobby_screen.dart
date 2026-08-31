import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../application/lobby_view.dart';
import '../../application/room_controller.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/room_visibility.dart';
import '../../domain/lobby_hint.dart';
import '../widgets/glitch_title.dart';
import '../widgets/player_tile.dart';
import '../widgets/room_code_block.dart';
import '../widgets/scanning_spinner.dart';
import '../widgets/settings_row.dart';

/// Lobby de una sala persistente (ruta `/lobby/:roomId`), rediseñado según
/// `lobby/code.html`: fondo con scanlines, título "Buscando rival…" con
/// glitch, animación de teclado escaneando, y el bloque amarillo con el
/// código de sala. Debajo convive la funcionalidad real: lista de jugadores
/// y controles de host / invitado.
///
/// El host gestiona ajustes e inicia la partida cuando todos están listos;
/// los invitados solo marcan su "Estoy listo".
class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key, this.roomId});

  /// Id de la sala. Lo inyecta el router desde
  /// `state.pathParameters['roomId'] ?? state.extra as String?`.
  final String? roomId;

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  // '—' es un símbolo, no requiere traducción.
  static const _kBastaEmptyCategories = '—';

  /// Timer de cuenta atrás para salas en `paused`: fuerza el rebuild para
  /// que `lobbyViewProvider` recalcule los segundos restantes (dependen del
  /// reloj de pared, no de un stream) y, al vencer la gracia, muestre la
  /// vista de sala cerrada.
  Timer? _pausedTimer;

  /// Evita navegar a la partida más de una vez: el stream de la sala sigue
  /// emitiendo con el mismo `matchId` mientras la sala existe.
  bool _navigatedToGame = false;

  /// Navega a `/sprint`, `/duel` o `/basta` en cuanto la sala tiene un
  /// `matchId` (el host pulsó "Iniciar partida" y el repositorio creó el
  /// match).
  void _maybeGoToGame(LobbyView view) {
    final route = view.gameRoute;
    if (view.room?.matchId == null || route == null || _navigatedToGame || !mounted) {
      return;
    }
    _navigatedToGame = true;

    Future.microtask(() {
      if (!mounted) return;
      context.go(route);
    });
  }

  Future<void> _leaveRoom() async {
    await ref.read(roomControllerProvider.notifier).leaveRoom();
    if (mounted) context.go('/home');
  }

  void _startGame() {
    ref.read(roomControllerProvider.notifier).startGame();
  }

  void _toggleReady() {
    ref.read(roomControllerProvider.notifier).toggleReady();
  }

  @override
  Widget build(BuildContext context) {
    final roomId = widget.roomId;
    if (roomId == null) {
      return _buildMessage(
        context,
        icon: Icons.meeting_room_outlined,
        title: context.l10n.lobbyRoomNotSpecified,
        message: context.l10n.lobbyOpenFromValidRoom,
      );
    }

    final view = ref.watch(lobbyViewProvider(roomId));
    _maybeGoToGame(view);

    // Mostrar errores del RoomController (p. ej. "espera a que todos estén
    // listos para empezar") en un SnackBar.
    ref.listen<RoomState>(roomControllerProvider, (prev, next) {
      final error = next.error;
      if (error != null && error != prev?.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
      }
    });

    switch (view.viewState) {
      case LobbyViewState.loading:
        _stopPausedCountdown();
        return _buildLoading(context);
      case LobbyViewState.error:
        _stopPausedCountdown();
        return _buildMessage(
          context,
          icon: Icons.cloud_off_outlined,
          title: context.l10n.lobbyRoomLoadError,
          message: context.l10n.lobbyCheckConnectionRetry,
        );
      case LobbyViewState.closed:
        _stopPausedCountdown();
        return _buildClosed(context);
      case LobbyViewState.starting:
        _stopPausedCountdown();
        return _buildStarting(context);
      case LobbyViewState.hostReconnecting:
        _startPausedCountdown();
        return _buildHostReconnecting(context, view);
      case LobbyViewState.lobby:
        _stopPausedCountdown();
        return _buildLobby(context, view);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Countdown de sala en pausa (host desconectado)
  // ─────────────────────────────────────────────────────────────────────────

  void _startPausedCountdown() {
    if (_pausedTimer != null) return;
    _pausedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _stopPausedCountdown() {
    _pausedTimer?.cancel();
    _pausedTimer = null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Scaffold con scanlines + top bar (reutilizado por todas las vistas)
  // ─────────────────────────────────────────────────────────────────────────

  Widget _shell(Widget child) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.background)),
          const Positioned.fill(child: ScanlineOverlay(opacity: 0.4)),
          SafeArea(
            child: Column(
              children: [
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Vistas de estado (loading / cerrada / error / partida arrancando)
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildLoading(BuildContext context) {
    return _shell(
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ScanningSpinner(),
            const SizedBox(height: 24),
            Text(
              context.l10n.lobbyLoadingRoom,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: AppColors.primaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClosed(BuildContext context) {
    return _buildMessage(
      context,
      icon: Icons.lock_outline,
      title: context.l10n.lobbyRoomClosed,
      message: context.l10n.lobbyRoomClosedMessage,
    );
  }

  Widget _buildStarting(BuildContext context) {
    return _shell(
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ScanningSpinner(),
            const SizedBox(height: 24),
            Text(
              context.l10n.lobbyStartingMatch,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: AppColors.primaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Vista temporal mientras el host está desconectado (sala en `paused`):
  /// cuenta atrás de la ventana de reconexión y salida limpia a Home.
  Widget _buildHostReconnecting(BuildContext context, LobbyView view) {
    return _shell(
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ScanningSpinner(),
              const SizedBox(height: 24),
              Text(
                context.l10n.lobbyHostReconnecting,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.lobbyHostReconnectingMessage(
                  view.pausedRemainingSeconds,
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              NeoButton(
                label: context.l10n.lobbyBackToHome,
                expand: true,
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
  }) {
    return _shell(
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: AppColors.onSurfaceVariant),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              NeoButton(
                label: context.l10n.lobbyBackToHome,
                expand: true,
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Lobby
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildLobby(BuildContext context, LobbyView view) {
    final room = view.room!;
    final user = ref.watch(currentUserProvider).value;
    final players = view.sortedPlayers;

    return _shell(
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 4),
          const GlitchTitle(),
          const SizedBox(height: 24),
          // const _KeyScanBox(),
          const SizedBox(height: 24),
          RoomCodeBlock(code: room.code),
          const SizedBox(height: 28),
          Row(
            children: [
              const Expanded(
                child: Divider(thickness: 4, color: AppColors.stroke),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  context.l10n.lobbyPlayersCount(
                    room.maxPlayers,
                    players.length,
                  ),
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const Expanded(
                child: Divider(thickness: 4, color: AppColors.stroke),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final player in players)
            PlayerTile(player: player, isMe: player.uid == user?.id),
          const SizedBox(height: 16),
          if (view.isHost)
            _buildHostPanel(context, view)
          else
            _buildGuestPanel(context, view),
          const SizedBox(height: 8),
          _buildLeaveButton(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLeaveButton() {
    return NeoButton(
      label: context.l10n.lobbyLeaveRoom,
      icon: Icons.logout,
      expand: true,
      danger: true,
      onPressed: _leaveRoom,
    );
  }

  /// Panel del host: resumen de ajustes + editar + iniciar partida.
  Widget _buildHostPanel(BuildContext context, LobbyView view) {
    final room = view.room!;
    final hint = switch (view.hint) {
      LobbyHostHint.waitingPlayers => context.l10n.lobbyHostWaitingPlayers,
      LobbyHostHint.allMustBeReady => context.l10n.lobbyAllMustBeReady,
      LobbyHostHint.none => null,
    };

    return NeoBox(
      color: AppColors.surfaceContainer,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'AJUSTES DE LA SALA',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SettingsRow(
            icon: Icons.timer_outlined,
            label: context.l10n.lobbySettingTimer,
            value: '${room.timerSeconds} s',
          ),
          SettingsRow(
            icon: Icons.visibility_outlined,
            label: context.l10n.lobbySettingVisibility,
            value: room.visibility == RoomVisibility.public
                ? context.l10n.lobbyVisibilityPublic
                : context.l10n.lobbyVisibilityPrivate,
          ),
          if (room.mode == GameMode.duel) ...[
            SettingsRow(
              icon: Icons.translate,
              label: context.l10n.lobbySettingTranslation,
              value: room.direction.label,
            ),
            SettingsRow(
              icon: Icons.category_outlined,
              label: context.l10n.lobbySettingCategory,
              value: room.category.isEmpty
                  ? context.l10n.lobbyCategoryAll
                  : TranslationDictionary.categoryLabel(room.category),
            ),
          ],
          if (room.mode == GameMode.basta) ...[
            SettingsRow(
              icon: Icons.repeat,
              label: context.l10n.lobbySettingRounds,
              value: '${room.rounds}',
            ),
            SettingsRow(
              
              icon: Icons.category_outlined,
              label: context.l10n.lobbySettingCategories,
              value: room.categories.isEmpty
                  ? _kBastaEmptyCategories
                  : '${room.categories.length}',
            ),
          ],
          SettingsRow(
            icon: Icons.groups_outlined,
            label: context.l10n.lobbySettingPlayers,
            value: '${room.players.length}/${room.maxPlayers}',
          ),
          const SizedBox(height: 16),
          NeoButton(
            label: context.l10n.lobbyEditSettings,
            icon: Icons.tune,
            expand: true,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.onSurface,
            onPressed: () {
              // Edita la sala actual (push): al guardar vuelve al lobby sin
              // perder a los jugadores ni crear una sala nueva.
              context.push('/lobby/${room.id}/edit');
            },
          ),
          const SizedBox(height: 8),
          NeoButton(
            label: context.l10n.lobbyStartMatch,
            icon: Icons.play_arrow,
            expand: true,
            onPressed: view.canStart ? _startGame : null,
            backgroundColor: AppColors.success,
            foregroundColor: view.canStart ? const Color.fromARGB(255, 255, 255, 255) : AppColors.onSurfaceVariant,
          ),
          if (hint != null) ...[
            const SizedBox(height: 8),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Panel del invitado: único botón grande "Estoy listo".
  Widget _buildGuestPanel(BuildContext context, LobbyView view) {
    final user = ref.watch(currentUserProvider).value;
    final ready = view.meReady;

    return NeoBox(
      color: AppColors.surfaceContainer,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NeoButton(
            label: ready
                ? context.l10n.lobbyReadyLabel
                : context.l10n.lobbyNotReadyLabel,
            icon: ready ? Icons.check : Icons.check_box_outline_blank,
            expand: true,
            backgroundColor: ready
                ? AppColors.success
                : AppColors.primaryContainer,
            foregroundColor: ready
                ? AppColors.background
                : AppColors.onPrimaryContainer,
            onPressed: user == null ? null : _toggleReady,
          ),
          const SizedBox(height: 8),
          Text(
            ready
                ? context.l10n.lobbyWaitingForHost
                : context.l10n.lobbyMarkReadyPrompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pausedTimer?.cancel();
    super.dispose();
  }
}
