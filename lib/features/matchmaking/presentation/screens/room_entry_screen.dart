import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';
import '../widgets/room_entry_help_button.dart';

/// Pantalla intermedia del flujo de salas: elegir entre crear una sala
/// nueva o unirse a una existente (por código o desde el listado público),
/// con el estilo brutalista de la app.
///
/// Se llega desde el tab Home (`/home`) con el modo elegido como `extra`.
/// Al pulsar atrás se vuelve al shell conservando su estado (rutas T5).
class RoomEntryScreen extends StatelessWidget {
  const RoomEntryScreen({super.key, this.mode});

  final GameMode? mode;

  GameMode get _mode => mode ?? GameMode.sprint;

  bool get _isDuel => _mode == GameMode.duel;
  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent => _isDuel ? AppColors.secondary: _isBasta ? AppColors.idle : AppColors.primaryContainer;

  String _modeTitle(BuildContext context) => switch (_mode) {
        GameMode.duel => context.l10n.roomEntryModeDuelTitle,
        GameMode.basta => context.l10n.roomEntryModeBastaTitle,
        GameMode.sprint => context.l10n.roomEntryModeSprintTitle,
      };

  String _modeDescription(BuildContext context) => switch (_mode) {
        GameMode.duel => context.l10n.roomEntryModeDuelDescription,
        GameMode.basta => context.l10n.roomEntryModeBastaDescription,
        GameMode.sprint => context.l10n.roomEntryModeSprintDescription,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        RoomEntryHelpButton(mode: _mode),
                      ],
                    ),
                    const SizedBox(height: 16),
                    NeoBox(
                      width: double.infinity,
                      color: AppColors.surfaceContainer,
                      offset: 0,
                      borderWidth: 4,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeoBox(
                            width: 80,
                            height: 80,
                            color: _accent,
                            offset: 4,
                            alignment: Alignment.center,
                            child: Icon(
                              _isDuel
                                  ? Icons.sports_kabaddi
                                  : (_isBasta
                                      ? Icons.category_outlined
                                      : Icons.timer),
                              size: 48,
                              color: _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _modeTitle(context).toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: _accent,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _modeDescription(context),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    NeoButton(
                      label: context.l10n.roomEntryCreateRoom,
                      icon: Icons.add,
                      expand: true,
                      backgroundColor:_isDuel ? AppColors.onSecondary : _isBasta ? AppColors.idle : AppColors.primaryContainer ,
                      foregroundColor: _isDuel ? AppColors.onSurface : AppColors.bg,
                      onPressed: () => context.push('/room-entry/create', extra: _mode),
                    ),
                    const SizedBox(height: 16),
                    NeoButton(
                      label: context.l10n.roomEntryJoinRoom,
                      icon: Icons.login,
                      expand: true,
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.onSurface,
                      onPressed: () => context.push('/room-entry/join', extra: _mode),
                    ),
                    const SizedBox(height: 32),
                    // ── Práctica en solitario (sin red) ──────────────────
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        '-----------------------------------------------------',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          color: _accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    NeoButton(
                      label: context.l10n.roomEntryPracticeSinglePlayer,
                      icon: Icons.person,
                      expand: true,
                      backgroundColor: AppColors.surface,
                      foregroundColor: _accent,
                      onPressed: () =>
                          context.push('/practice/config', extra: _mode),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
