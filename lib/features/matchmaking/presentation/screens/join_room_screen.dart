import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../application/room_controller.dart';
import '../../domain/entities/game_mode.dart';
import '../widgets/code_box.dart';
import '../widgets/empty_public_rooms.dart';
import '../widgets/public_room_tile.dart';

/// Unirse a una sala (T10): por código de 4 caracteres o desde el listado
/// en vivo de salas públicas del modo elegido, con el estilo brutalista.
///
/// Al unirse con éxito, el [RoomController] pasa a `inLobby` y la pantalla
/// navega a `/lobby/:roomId`. Los errores del join (código inválido, sala
/// llena/cerrada, sin sesión) se muestran con un snackbar.
class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({super.key, this.mode});

  final GameMode? mode;

  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  final _codeController = TextEditingController();

  GameMode get _mode => widget.mode ?? GameMode.sprint;

  bool get _isDuel => _mode == GameMode.duel;

 Color get _accent =>
      _isDuel ? AppColors.secondary : _mode == GameMode.basta ? AppColors.idle: AppColors.primaryContainer;

  Color get _accentForeground =>
      _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;

  @override
  void initState() {
    super.initState();
    ref.listenManual<RoomState>(roomControllerProvider, (prev, next) {
      if (!mounted) return;
      if (next.status == RoomStatus.inLobby && next.room != null) {
        context.go('/lobby/${next.room!.id}');
      } else if (next.status == RoomStatus.error &&
          next.error != null &&
          prev?.status != RoomStatus.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  /// La normalización (trim/mayúsculas) y la validación de longitud viven en
  /// `RoomController.joinByCode`: un código inválido llega como error del
  /// controller (mostrado por el `ref.listen` de `initState`), igual que un
  /// código que no corresponde a ninguna sala.
  Future<void> _joinByCode() =>
      ref.read(roomControllerProvider.notifier).joinByCode(_codeController.text);

  @override
  Widget build(BuildContext context) {
    final joining =
        ref.watch(roomControllerProvider.select((s) => s.status)) ==
            RoomStatus.joining;
    final publicRooms = ref.watch(publicRoomsProvider(_mode));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.joinRoomTitle)),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // NeoModeHeader(
              //   isDuel: _isDuel,
              //   title: _isDuel
              //       ? context.l10n.joinRoomModeDuelTitle :
              //       _mode == GameMode.basta  ? context.l10n.roomEntryModeBastaTitle 
              //       : context.l10n.joinRoomModeSprintTitle,
              //   description: _isDuel
              //       ? context.l10n.joinRoomModeDuelDescription :
              //       _mode == GameMode.basta  ? context.l10n.roomEntryModeBastaDescription
              //       : context.l10n.joinRoomModeSprintDescription,
              // ),
              const SizedBox(height: 20),
              CodeBox(
                controller: _codeController,
                accent: _accent,
                onSubmitted: joining ? null : (_) => _joinByCode(),
              ),
              const SizedBox(height: 12),
              NeoButton(
                label: joining
                    ? context.l10n.joinRoomJoining
                    : context.l10n.joinRoomJoin,
                icon: Icons.login,
                expand: true,
                backgroundColor: _accent,
                foregroundColor: _accentForeground,
                onPressed: joining ? null : _joinByCode,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.joinRoomCodeHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(
                    context.l10n.joinRoomPublicRoomsTitle,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _isDuel
                        ? context.l10n.joinRoomModeDuelTag :
                        _mode == GameMode.basta  ? context.l10n.roomEntryModeBastaTitle
                        : context.l10n.joinRoomModeSprintTag,
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: _accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: publicRooms.when(
                  data: (rooms) => rooms.isEmpty
                      ? const EmptyPublicRooms()
                      : ListView.separated(
                          itemCount: rooms.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) => PublicRoomTile(
                            room: rooms[index],
                            accent: _accent,
                            onTap: joining
                                ? null
                                : () => ref
                                    .read(roomControllerProvider.notifier)
                                    .joinPublic(rooms[index].id, mode: _mode),
                          ),
                        ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  error: (error, _) => Center(
                    child: Text(
                      context.l10n.joinRoomPublicRoomsError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
