import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/room_visibility.dart';
import 'settings_row.dart';

/// Resumen de los ajustes de una sala (tiempo, visibilidad, modo, jugadores).
///
/// Lo usan tanto el host (dentro de su panel, con controles de editar/
/// iniciar) como el invitado (panel de solo lectura), evitando duplicar
/// las filas de [SettingsRow] en cada pantalla.
class RoomSettingsSummary extends StatelessWidget {
  const RoomSettingsSummary({super.key, required this.room});

  final Room room;

  static const _kBastaEmptyCategories = '—';

  @override
  Widget build(BuildContext context) {
    return Column(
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
      ],
    );
  }
}
