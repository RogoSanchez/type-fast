import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';
import 'game_rules_dialog.dart';

class RoomEntryHelpButton extends StatelessWidget {
  const RoomEntryHelpButton({super.key, required this.mode, this.size = 48});

  final GameMode mode;
  final double size;

  Color get _accent => switch (mode) {
        GameMode.duel => AppColors.secondary,
        GameMode.basta => AppColors.idle,
        GameMode.sprint => AppColors.primaryContainer,
      };

  Color get _foreground => switch (mode) {
        GameMode.duel => AppColors.onSecondary,
        GameMode.basta => AppColors.bg,
        GameMode.sprint => AppColors.onPrimaryContainer,
      };

  @override
  Widget build(BuildContext context) {
    final tooltip = context.l10n.roomEntryHelpTooltip;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: GestureDetector(
          onTap: () => showGameRulesDialog(context, mode),
          child: NeoBox(
            width: size,
            height: size,
            color: _accent,
            offset: 4,
            borderWidth: 4,
            alignment: Alignment.center,
            child: Icon(
              Icons.question_mark_rounded,
              size: 28,
              color: _foreground,
            ),
          ),
        ),
      ),
    );
  }
}
