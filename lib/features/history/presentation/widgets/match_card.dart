import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_badge.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/match_outcome.dart';
import '../../domain/entities/match_record.dart';

/// Tarjeta de una partida en el historial.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.record});

  final MatchRecord record;

  bool get _isSprint => record.mode == GameMode.sprint;

  @override
  Widget build(BuildContext context) {
    final outcome = record.outcome;
    final badgeColor = _isSprint ? AppColors.primary : AppColors.error;
    final badgeText = _isSprint ? AppColors.onPrimary : AppColors.onError;
    final date = DateTime.fromMillisecondsSinceEpoch(record.playedAt);

    return NeoBox(
      color: AppColors.surface,
      offset: 6,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabecera: badge + fecha, icono de resultado a la derecha.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeoBadge(
                label: _isSprint
                    ? context.l10n.matchCardSprintMode
                    : context.l10n.matchCardDuelMode,
                color: badgeColor,
                foreground: badgeText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    context.l10n.matchCardDate(
                      date.day.toString().padLeft(2, '0'),
                      date.hour.toString().padLeft(2, '0'),
                      date.minute.toString().padLeft(2, '0'),
                      date.month.toString().padLeft(2, '0'),
                      date.year,
                    ),
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Icon(
                switch (outcome) {
                  MatchOutcome.win => Icons.emoji_events,
                  MatchOutcome.draw => Icons.handshake,
                  MatchOutcome.loss => Icons.sentiment_dissatisfied,
                },
                size: 36,
                color: switch (outcome) {
                  MatchOutcome.win => AppColors.idle,
                  MatchOutcome.draw => AppColors.outline,
                  MatchOutcome.loss => AppColors.onSecondary,
                },
              ),
            ],
          ),
          const Divider(
            thickness: 2,
            color: AppColors.outlineVariant,
            height: 24,
          ),
          Row(
            children: [
              _miniStat(context.l10n.matchCardStatWords, '${record.score}'),
              const SizedBox(width: 12),
              _miniStat(
                context.l10n.matchCardStatWpm,
                record.wpm.toStringAsFixed(1),
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              _miniStat(
                context.l10n.matchCardStatAcc,
                '${(record.accuracy * 100).round()}%',
                color: outcome == MatchOutcome.loss
                    ? AppColors.error
                    : AppColors.onSurface,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color ?? AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}