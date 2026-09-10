import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';

Future<void> showGameRulesDialog(BuildContext context, GameMode mode) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      final modeTitle = _modeTitle(ctx, mode);
      final accent = _accent(mode);
      final foreground = _foreground(mode);
      return AlertDialog(
        backgroundColor: AppColors.surfaceContainer,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.stroke, width: 4),
        ),
        title: Text(
          '${l10n.gameRulesTitle} - $modeTitle',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Section(
                  header: l10n.gameRulesObjectiveTitle,
                  body: _objective(ctx, mode),
                  accent: accent,
                ),
                const SizedBox(height: 12),
                _Section(
                  header: l10n.gameRulesHowToTitle,
                  body: _howTo(ctx, mode),
                  accent: accent,
                ),
                const SizedBox(height: 12),
                _Section(
                  header: l10n.gameRulesRulesTitle,
                  body: _rules(ctx, mode),
                  accent: accent,
                ),
                const SizedBox(height: 12),
                _Section(
                  header: l10n.gameRulesScoringTitle,
                  body: _scoring(ctx, mode),
                  accent: accent,
                ),
              ],
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          NeoButton(
            label: l10n.dialogClose,
            backgroundColor: accent,
            foregroundColor: foreground,
            fontSize: 14,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      );
    },
  );
}

String _modeTitle(BuildContext context, GameMode mode) {
  final l10n = context.l10n;
  return switch (mode) {
    GameMode.sprint => l10n.roomEntryModeSprintTitle,
    GameMode.duel => l10n.roomEntryModeDuelTitle,
    GameMode.basta => l10n.roomEntryModeBastaTitle,
  }.toUpperCase();
}

Color _accent(GameMode mode) {
  return switch (mode) {
    GameMode.sprint => AppColors.primaryContainer,
    GameMode.duel => AppColors.secondary,
    GameMode.basta => AppColors.idle,
  };
}

Color _foreground(GameMode mode) {
  return switch (mode) {
    GameMode.sprint => AppColors.onPrimaryContainer,
    GameMode.duel => AppColors.onSecondary,
    GameMode.basta => AppColors.bg,
  };
}

IconData _icon(GameMode mode) {
  return switch (mode) {
    GameMode.sprint => Icons.timer,
    GameMode.duel => Icons.sports_kabaddi,
    GameMode.basta => Icons.category_outlined,
  };
}

String _objective(BuildContext context, GameMode mode) {
  final l10n = context.l10n;
  return switch (mode) {
    GameMode.sprint => l10n.gameRulesObjectiveSprint,
    GameMode.duel => l10n.gameRulesObjectiveDuel,
    GameMode.basta => l10n.gameRulesObjectiveBasta,
  };
}

String _howTo(BuildContext context, GameMode mode) {
  final l10n = context.l10n;
  return switch (mode) {
    GameMode.sprint => l10n.gameRulesHowToSprint,
    GameMode.duel => l10n.gameRulesHowToDuel,
    GameMode.basta => l10n.gameRulesHowToBasta,
  };
}

String _rules(BuildContext context, GameMode mode) {
  final l10n = context.l10n;
  return switch (mode) {
    GameMode.sprint => l10n.gameRulesRulesSprint,
    GameMode.duel => l10n.gameRulesRulesDuel,
    GameMode.basta => l10n.gameRulesRulesBasta,
  };
}

String _scoring(BuildContext context, GameMode mode) {
  final l10n = context.l10n;
  return switch (mode) {
    GameMode.sprint => l10n.gameRulesScoringSprint,
    GameMode.duel => l10n.gameRulesScoringDuel,
    GameMode.basta => l10n.gameRulesScoringBasta,
  };
}

class _Section extends StatelessWidget {
  const _Section({
    required this.header,
    required this.body,
    required this.accent,
  });

  final String header;
  final String body;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          header.toUpperCase(),
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
