import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../features/matchmaking/domain/entities/game_mode.dart';
import '../../application/offline_room_controller.dart';
import '../../data/networking/lan_permissions.dart';
import '../../domain/entities/discovered_room.dart';

/// Busca salas LAN en la red local y permite unirse a una de ellas.
class LanDiscoverScreen extends ConsumerStatefulWidget {
  const LanDiscoverScreen({super.key, this.mode});

  final GameMode? mode;

  @override
  ConsumerState<LanDiscoverScreen> createState() => _LanDiscoverScreenState();
}

class _LanDiscoverScreenState extends ConsumerState<LanDiscoverScreen> {
  bool _scanStarted = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual<OfflineRoomState>(offlineRoomControllerProvider, (prev, next) {
      if (!mounted) return;
      if (next.status == OfflineRoomStatus.inLobby && next.room != null) {
        context.go('/offline/lobby');
      } else if (next.status == OfflineRoomStatus.error &&
          next.error != null &&
          prev?.status != OfflineRoomStatus.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });
  }

  Future<void> _scan() async {
    if (!await LanPermissions.showDisclosure(context)) return;
    if (!mounted) return;
    setState(() => _scanStarted = true);
    final outcome = await ref.read(offlineRoomControllerProvider.notifier).startScan();

    if (outcome == LanPermissionOutcome.permissionDenied && mounted) {
      setState(() => _scanStarted = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text(
            'Permiso de red local necesario para escanear (concedido en Ajustes).',
          ),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offlineRoomControllerProvider);
    final rooms = state.discoveredRooms;
    final scanning = state.status == OfflineRoomStatus.scanning;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('BUSCAR EN RED'),
      centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 4,),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              NeoButton(
                label: scanning && _scanStarted ? 'ESCANEANDO…' : 'ESCANEAR RED',
                icon: Icons.wifi_find,
                expand: true,
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                onPressed: scanning && _scanStarted ? null : _scan,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: rooms.isEmpty && scanning
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: AppColors.primaryContainer,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Buscando salas en tu red WiFi…',
                              style: TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: rooms.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _RoomTile(room: rooms[index], onTap: () => _join(rooms[index])),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _join(LanDiscoveredRoom room) async {
    await ref.read(offlineRoomControllerProvider.notifier).join(room);
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room, required this.onTap});
  final LanDiscoveredRoom room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDuel = room.mode == 'duel';
    final accent = isDuel ? AppColors.secondary : AppColors.primaryContainer;
    return GestureDetector(
      onTap: onTap,
      child: NeoBox(
        color: AppColors.surfaceContainer,
        offset: 4,
        borderWidth: 4,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.wifi, color: accent, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.hostName,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${room.mode.toUpperCase()} • ${room.maxPlayers} jug. • ${room.timerSeconds}s',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}