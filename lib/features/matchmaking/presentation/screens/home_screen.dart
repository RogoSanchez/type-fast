import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/audio/bg_music.dart';
import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../application/room_recovery_controller.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/room.dart';
import '../../domain/host_recovery.dart';
import '../widgets/greeting_box.dart';
import '../widgets/mode_card.dart';

/// Pantalla principal (tab Home del shell):
/// Además muestra una notificación flotante en la parte superior
/// cuando el host reabre la app con una sala que dejó en paused por una
/// caída breve de conexión (< 1 min): le pregunta si quiere recuperarla o
/// cerrarla. Si responde que sí, navega al lobby; si responde que no (o no
/// responde), la sala se purga en Firebase y se olvida.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Oculta la notificación tras responder (Sí/No) o vencer el temporizador.
  bool _bannerDismissed = false;

  bool _musicStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_musicStarted) return;
      _musicStarted = true;
      BgMusic.init().then((_) {
        if (mounted) BgMusic.play();
      });
      AvatarIcon.warmup();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(staleRoomsCleanupProvider);
    final displayName =
        ref.watch(currentUserProvider.select((u) => u.value?.displayName));
    final recoverable = ref.watch(recoverMyRoomProvider).value;

    return SafeArea(
      top: false,
      child: Stack(
        children: [
          Positioned.fill(child: _buildContent(context, displayName)),
          // Notificación flotante de recuperación de sala (solo si hay una
          // sala paused del host dentro de la ventana de gracia).
          if (recoverable != null && !_bannerDismissed)
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: _RecoverRoomBanner(
                room: recoverable,
                onYes: () => _recoverRoom(recoverable),
                onNo: () => _closeRoom(recoverable),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, String? displayName) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                children: [
                  GreetingBox(
                    name: displayName ?? context.l10n.matchmakingHomeGreeting,
                  ),
                  const SizedBox(height: 20),
                  if (wide)
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: ModeCard(mode: GameMode.sprint)),
                        SizedBox(width: 20),
                        Expanded(child: ModeCard(mode: GameMode.duel)),
                        SizedBox(width: 20),
                        Expanded(child: ModeCard(mode: GameMode.basta)),
                      ],
                    )
                  else ...[
                    const ModeCard(mode: GameMode.sprint),
                    const SizedBox(height: 20),
                    const ModeCard(mode: GameMode.duel),
                    const SizedBox(height: 20),
                    const ModeCard(mode: GameMode.basta),
                  ],
                  const SizedBox(height: 20),
                  // Acceso directo al modo LAN: se entra sin
                  // cerrar la sesión online; la identidad de la sala es la
                  // local.
                  NeoButton(
                    label: 'JUGAR EN RED LOCAL (LAN)',
                    icon: Icons.wifi_tethering,
                    expand: true,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primaryContainer,
                    onPressed: () => context.push('/offline'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// El host acepta recuperar la sala: se restaura a 'lobby' (si sigue dentro
  /// de la gracia) y se navega al lobby. Si ya venció el plazo, se avisa y se
  /// olvida la sala.
  Future<void> _recoverRoom(Room room) async {
    setState(() => _bannerDismissed = true);
    final outcome = await ref.read(roomRecoveryControllerProvider).recover(room);
    if (!mounted) return;
    if (outcome == RoomRecoveryOutcome.gone) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.homeRecoverRoomGone)),
        );
      return;
    }
    context.go('/lobby/${room.id}');
  }

  /// El host rechaza la recuperación (o no responde): la sala se purga y se
  /// olvida su id para no volver a preguntar.
  Future<void> _closeRoom(Room room) async {
    if (mounted) setState(() => _bannerDismissed = true);
    await ref.read(roomRecoveryControllerProvider).discard(room);
  }
}

/// Notificación flotante de recuperación de sala
///
/// Muestra la sala abierta del host y dos botones (Sí/No) con una cuenta atrás
/// ligada a la ventana de gracia del repositorio (1 min). Si caduca sin
/// respuesta, dispara [onNo] para que la UI purgue la sala.
class _RecoverRoomBanner extends StatefulWidget {
  const _RecoverRoomBanner({
    required this.room,
    required this.onYes,
    required this.onNo,
  });

  final Room room;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  State<_RecoverRoomBanner> createState() => _RecoverRoomBannerState();
}

class _RecoverRoomBannerState extends State<_RecoverRoomBanner> {
  late int _remainingSec = hostGraceRemainingSeconds(widget.room.hostDisconnectedAt);
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      final next = hostGraceRemainingSeconds(widget.room.hostDisconnectedAt);
      if (next <= 0) {
        // No respondió a tiempo: limpiar la sala.
        _handleNo();
        return;
      }
      setState(() => _remainingSec = next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _handleYes() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    widget.onYes();
  }

  void _handleNo() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    widget.onNo();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          border: Border.all(color: AppColors.stroke, width: 4),
          boxShadow: const [AppHardShadow.offset],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.meeting_room_outlined,
                  color: AppColors.primaryContainer,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.homeRecoverRoomTitle,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.homeRecoverRoomMessage(_remainingSec),
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: NeoButton(
                    label: context.l10n.homeRecoverRoomYes,
                    icon: Icons.check,
                    fontSize: 12,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    onPressed: _handleYes,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NeoButton(
                    label: context.l10n.homeRecoverRoomNo,
                    icon: Icons.close,
                    fontSize: 12,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    danger: true,
                    onPressed: _handleNo,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
