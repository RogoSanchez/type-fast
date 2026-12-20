import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';
import '../widgets/room_entry_actions.dart';
import '../widgets/room_entry_header.dart';
import '../widgets/room_entry_help_button.dart';

class RoomEntryScreen extends StatelessWidget {
  const RoomEntryScreen({super.key, this.mode});

  final GameMode? mode;

  GameMode get _mode => mode ?? GameMode.sprint;

  bool get _isDuel => _mode == GameMode.duel;
  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent => _isDuel
      ? AppColors.secondary
      : _isBasta
          ? AppColors.idle
          : AppColors.primaryContainer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titleUpper = switch (_mode) {
      GameMode.duel => l10n.roomEntryModeDuelTitle,
      GameMode.basta => l10n.roomEntryModeBastaTitle,
      GameMode.sprint => l10n.roomEntryModeSprintTitle,
    }
        .toUpperCase();
    final description = switch (_mode) {
      GameMode.duel => l10n.roomEntryModeDuelDescription,
      GameMode.basta => l10n.roomEntryModeBastaDescription,
      GameMode.sprint => l10n.roomEntryModeSprintDescription,
    };

    final viewHeight = MediaQuery.sizeOf(context).height;
    final viewPadding = MediaQuery.paddingOf(context);
    final minHeight =
        viewHeight - viewPadding.top - viewPadding.bottom - 32;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 560,
                minHeight: minHeight > 0 ? minHeight : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      RoomEntryHelpButton(mode: _mode),
                    ],
                  ),
                  const SizedBox(height: 16),
                  RoomEntryHeader(
                    accent: _accent,
                    icon: _isDuel
                        ? Icons.sports_kabaddi
                        : (_isBasta ? Icons.category_outlined : Icons.timer),
                    iconColor: _isDuel
                        ? AppColors.onSecondary
                        : AppColors.onPrimaryContainer,
                    titleUpper: titleUpper,
                    description: description,
                  ),
                  const SizedBox(height: 28),
                  RoomEntryActions(
                    accent: _accent,
                    createLabel: l10n.roomEntryCreateRoom,
                    joinLabel: l10n.roomEntryJoinRoom,
                    practiceLabel: l10n.roomEntryPracticeSinglePlayer,
                    createBackground: _isDuel
                        ? AppColors.onSecondary
                        : _isBasta
                            ? AppColors.idle
                            : AppColors.primaryContainer,
                    createForeground:
                        _isDuel ? AppColors.onSurface : AppColors.bg,
                    onCreate: () =>
                        context.push('/room-entry/create', extra: _mode),
                    onJoin: () =>
                        context.push('/room-entry/join', extra: _mode),
                    onPractice: () =>
                        context.push('/practice/config', extra: _mode),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
