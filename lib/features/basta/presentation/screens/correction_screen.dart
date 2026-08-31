import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../matchmaking/domain/entities/match.dart';
import '../../application/basta_controller.dart';
import '../../application/basta_correction_rows.dart';
import '../widgets/correction_row.dart';

/// Vista de la fase [BastaPhase.correcting] (mockup "word_review_compact"):
/// titular con sombra + chapa "LETRA: X" y, por categoría, una tarjeta por
/// jugador con su palabra, contador de vetos "X/Y" y el icono − para vetar
/// ([BastaController.vetoWord] pone o quita el veto).
///
/// En práctica no hay nada que vetar (un solo jugador, sin nodo).
class CorrectionScreen extends ConsumerWidget {
  const CorrectionScreen({super.key, this.match});

  /// Foto autoritativa del nodo (respuestas y vetos de TODOS); `null` en
  /// práctica (no hay nodo) o mientras el stream no ha emitido.
  final BastaMatch? match;

  // '—' es un símbolo, no requiere traducción.
  static const _emptyWord = '—';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bastaControllerProvider);
    // La tabla (jugadores, palabras y estado de veto) llega ya resuelta para
    // práctica, LAN y online. El nombre del jugador local es localizado, así
    // que lo aporta la UI.
    final correction =
        ref.watch(bastaCorrectionRowsProvider(context.l10n.bastaYouLabel));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 4),
        // Titular hero + subtítulo + chapa de letra (mockup).
        NeoHeroText(
          context.l10n.bastaCorrectionTitle,
          fontSize: 34,
          color: AppColors.primaryContainer,
          shadow: 5,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.bastaCorrectionSubtitle.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(
              context.l10n
                  .bastaRoundLabel(state.currentRound, state.totalRounds)
                  .toUpperCase(),
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: AppColors.tertiary,
              ),
            ),
            const Spacer(),
            if (state.letter.isNotEmpty)
              Transform.rotate(
                angle: 0.05,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryContainer,
                    border: Border.all(color: AppColors.stroke, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        offset: Offset(3, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.bastaLetterLabel.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: AppColors.shadow,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.letter,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.shadow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        for (final category in correction.categories) ...[
          _buildCategoryHeader(context, category),
          for (final row in correction.rowsByCategory[category] ?? const [])
            CorrectionRow(
              playerName: row.playerName,
              word: row.hasWord ? row.word : _emptyWord,
              isMe: row.isMe,
              vetoed: row.vetoed,
              vetoCount: row.vetoCount,
              playerCount: correction.playerCount,
              onVeto: row.canVeto
                  ? () => ref.read(bastaControllerProvider.notifier).vetoWord(
                        ownerId: row.playerId,
                        category: category,
                        word: row.word,
                      )
                  : null,
            ),
          const SizedBox(height: 10),
        ],
        if (state.categories.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              _emptyWord,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 12),
        // CADA jugador termina su propia corrección y pasa a su podio sin
        // esperar al host (BastaController.finishCorrection).
        NeoButton(
          label: context.l10n.bastaCorrectionFinish,
          icon: Icons.check,
          expand: true,
          fontSize: 18,
          backgroundColor: AppColors.tertiary,
          foregroundColor: AppColors.onTertiary,
          onPressed: () {
            ref.read(bastaControllerProvider.notifier).finishCorrection();
          },
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildCategoryHeader(BuildContext context, String category) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border.all(color: AppColors.stroke, width: 3),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              offset: Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          category.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: AppColors.tertiary,
          ),
        ),
      ),
    );
  }
}