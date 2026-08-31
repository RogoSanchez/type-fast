import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../matchmaking/presentation/widgets/glitch_title.dart';
import '../../../matchmaking/presentation/widgets/room_code_block.dart';
import '../../../matchmaking/presentation/widgets/settings_row.dart';
import '../../../matchmaking/domain/lobby_hint.dart';
import '../../application/lan_lobby_view.dart';
import '../../application/offline_room_controller.dart';
import '../../domain/entities/lan_player.dart';

/// Lobby de una sala LAN: misma estructura visual que el lobby online
/// (`GlitchTitle` + `RoomCodeBlock` + `SettingsRow`), reutilizando los widgets
/// existentes para que los ajustes del modo se muestren como online.
class LanLobbyScreen extends ConsumerStatefulWidget {
  const LanLobbyScreen({super.key});

  @override
  ConsumerState<LanLobbyScreen> createState() => _LanLobbyScreenState();
}

class _LanLobbyScreenState extends ConsumerState<LanLobbyScreen> {
  bool _navigatedToGame = false;

  @override
  Widget build(BuildContext context) {
    // El kickoff de la partida sigue en `OfflineRoomState` (no en la vista):
    // es un evento de transporte, no algo que renderizar en el lobby.
    final offlineState = ref.watch(offlineRoomControllerProvider);
    if (offlineState.status == OfflineRoomStatus.starting &&
        offlineState.matchSession != null &&
        !_navigatedToGame) {
      _navigatedToGame = true;
      Future.microtask(() {
        if (context.mounted) context.go('/offline/game');
      });
    }

    final view = ref.watch(lanLobbyViewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: switch (view.viewState) {
          LanLobbyViewState.connectionLost =>
            _centered('CONEXIÓN PERDIDA', 'El host se desconectó.', Icons.cloud_off),
          LanLobbyViewState.noRoom =>
            _centered('SALA', 'Sala no disponible.', Icons.meeting_room_outlined),
          LanLobbyViewState.lobby => _buildLobby(view),
        },
      ),
    );
  }

  Widget _buildLobby(LanLobbyView view) {
    final room = view.room!;
    final players = view.sortedPlayers;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 4),
        const GlitchTitle(),
        const SizedBox(height: 24),
        RoomCodeBlock(code: room.code),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(child: Divider(thickness: 4, color: AppColors.stroke)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '${room.playersCount}/${room.maxPlayers} JUGADORES',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            const Expanded(child: Divider(thickness: 4, color: AppColors.stroke)),
          ],
        ),
        const SizedBox(height: 12),
        for (final player in players)
          _LanPlayerTile(player: player, isMe: player.deviceId == view.myDeviceId),
        const SizedBox(height: 16),
        if (view.isHost)
          _buildHostPanel(view)
        else
          _buildGuestPanel(view),
        const SizedBox(height: 8),
        NeoButton(
          label: 'SALIR DE LA SALA',
          icon: Icons.logout,
          expand: true,
          danger: true,
          onPressed: _leave,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildHostPanel(LanLobbyView view) {
    final room = view.room!;
    final hint = switch (view.hint) {
      LobbyHostHint.waitingPlayers => 'Esperando jugadores…',
      LobbyHostHint.allMustBeReady => 'Espera a que todos estén listos',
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
            label: 'Tiempo',
            value: '${room.timerSeconds} s',
          ),
          if (room.mode == 'duel') ...[
            SettingsRow(
              icon: Icons.translate,
              label: 'Traducción',
              value: room.dictDirection == 'es-en'
                  ? 'ES → EN'
                  : room.dictDirection == 'en-es'
                      ? 'EN → ES'
                      : room.dictDirection,
            ),
            SettingsRow(
              icon: Icons.category_outlined,
              label: 'Categoría',
              value: room.category.isEmpty ? 'Todas' : room.category,
            ),
          ],
          if (room.mode == 'basta') ...[
            SettingsRow(
              icon: Icons.repeat,
              label: 'Rondas',
              value: '${room.rounds}',
            ),
            SettingsRow(
              
              icon: Icons.category_outlined,
              label: context.l10n.lobbySettingCategories,
              value: room.categories.isEmpty
                  ? "-"
                  : '${room.categories.length}',
            ),
          ],
          SettingsRow(
            icon: Icons.groups_outlined,
            label: 'Jugadores',
            value: '${room.players.length}/${room.maxPlayers}',
          ),
          const SizedBox(height: 16),
          NeoButton(
            label: 'INICIAR PARTIDA',
            icon: Icons.play_arrow,
            expand: true,
            onPressed: view.canStart ? _start : null,
            backgroundColor: AppColors.success,
            foregroundColor: view.canStart
                ? const Color.fromARGB(255, 255, 255, 255)
                : AppColors.onSurfaceVariant,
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

  Widget _buildGuestPanel(LanLobbyView view) {
    final room = view.room!;
    final ready = view.meReady;
    return NeoBox(
      color: AppColors.surfaceContainer,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Reutiliza el mismo bloque de ajustes que el host (solo lectura)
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
            label: 'Tiempo',
            value: '${room.timerSeconds} s',
          ),
          if (room.mode == 'duel') ...[
            SettingsRow(
              icon: Icons.translate,
              label: 'Traducción',
              value: room.dictDirection == 'es-en'
                  ? 'ES → EN'
                  : room.dictDirection == 'en-es'
                      ? 'EN → ES'
                      : room.dictDirection,
            ),
            SettingsRow(
              icon: Icons.category_outlined,
              label: 'Categoría',
              value: room.category.isEmpty ? 'Todas' : room.category,
            ),
          ],
          if (room.mode == 'basta') ...[
            SettingsRow(
              icon: Icons.repeat,
              label: 'Rondas',
              value: '${room.rounds}',
            ),
            SettingsRow(
              
              icon: Icons.category_outlined,
              label: context.l10n.lobbySettingCategories,
              value: room.categories.isEmpty
                  ? "-"
                  : '${room.categories.length}',
            ),
          ],
          SettingsRow(
            icon: Icons.groups_outlined,
            label: 'Jugadores',
            value: '${room.players.length}/${room.maxPlayers}',
          ),
          const SizedBox(height: 16),
          NeoButton(
            label: ready ? 'ESTOY LISTO ✓' : 'MARCAR LISTO',
            icon: ready ? Icons.check : Icons.check_box_outline_blank,
            expand: true,
            backgroundColor: ready ? AppColors.success : AppColors.primaryContainer,
            foregroundColor: ready ? AppColors.background : AppColors.onPrimaryContainer,
            onPressed: () => ref.read(offlineRoomControllerProvider.notifier).toggleReady(),
          ),
          const SizedBox(height: 8),
          Text(
            ready ? 'Esperando a que el host inicie' : 'Marca listo cuando quieras jugar',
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

  void _start() {
    ref.read(offlineRoomControllerProvider.notifier).startGame();
  }

  Future<void> _leave() async {
    await ref.read(offlineRoomControllerProvider.notifier).leave();
    if (mounted) context.go('/offline');
  }

  Widget _centered(String title, String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              title,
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
              label: 'VOLVER',
              icon: Icons.home,
              expand: true,
              onPressed: () => context.go('/offline'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de jugador LAN con la misma estética que `PlayerTile` online.
class _LanPlayerTile extends StatelessWidget {
  const _LanPlayerTile({required this.player, required this.isMe});
  final LanPlayer player;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final ready = player.ready;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.stroke, width: 4),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${player.displayName}${isMe ? ' (tú)' : ''}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ready ? 'LISTO' : 'ESPERANDO',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: ready ? AppColors.success : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (player.isHost) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                border: Border.all(color: AppColors.stroke, width: 2),
              ),
              child: const Text(
                'HOST',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onPrimaryContainer,
                ),
              ),
            ),
          ],
          const SizedBox(width: 8),
          if (ready)
            const Icon(Icons.check_circle, color: AppColors.success, size: 26)
          else
            const Icon(Icons.schedule, color: AppColors.onSurfaceVariant),
        ],
      ),
    );
  }
}
