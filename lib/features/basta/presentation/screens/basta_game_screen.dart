import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../application/basta_controller.dart';
import '../widgets/category_input_row.dart';

/// Color coral del CTA "¡BASTA PARA MÍ!" (mockup "categories").
const _coral = Color(0xFFFF6B6B);
const _onCoral = Color(0xFF3A0000);

/// Vista de la fase [BastaPhase.playing] (mockup "categories"): letra + timer
/// + contador de ronda, una fila de entrada por categoría (etiqueta amarilla
/// flotante) y el botón coral "Parar" (global) abajo.
///
/// El **Parar** es GLOBAL (reloj único): solo quien complete TODAS sus
/// categorías puede pulsarlo; el controlador persiste las respuestas propias y
/// escribe `roundPhase='correcting'` en el nodo. El resto de jugadores se une
/// a la corrección cuando el watcher detecta la fase (ver [BastaScreen]).
class BastaGameScreen extends ConsumerWidget {
  const BastaGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bastaControllerProvider);
    final timeLeft = state.timeLeft;
    final low = timeLeft <= 5;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTopBar(context, state),
        const SizedBox(height: 16),
        _buildStats(context, state, low),
        const SizedBox(height: 18),
        for (final category in state.categories) ...[
          CategoryInputRow(
            key: ValueKey(category),
            category: category,
            initialValue: state.answers[category] ?? '',
          ),
          const SizedBox(height: 12),
        ],
        if (state.categories.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              context.l10n.bastaGameNoCategories,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        if (state.categories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              context.l10n.bastaGameFilledCount(
                state.filledCount,
                state.categories.length,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: AppColors.outline,
              ),
            ),
          ),
        const SizedBox(height: 20),
        NeoButton(
          label: context.l10n.bastaGameStop,
          icon: Icons.stop,
          expand: true,
          fontSize: 22,
          backgroundColor: _coral,
          foregroundColor: _onCoral,
          // Solo quien complete TODAS las categorías puede detener el reloj
          // único (la ronda se detiene para todos).
          onPressed: state.complete
              ? () => ref.read(bastaControllerProvider.notifier).stop()
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          (state.complete
                  ? context.l10n.bastaGameStopHint
                  : context.l10n.bastaGameStopIncompleteHint)
              .toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// Barra superior: marca TYPE_FÁST + chapa "LETRA: X" girada (mockup).
  Widget _buildTopBar(BuildContext context, BastaState state) {
    return Row(
      children: [
        Text(
          'TYPE FAST',
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            letterSpacing: -1,
            color: AppColors.primary,
          ),
        ),
        const Spacer(),
        if (state.letter.isNotEmpty)
          Transform.rotate(
            angle: -0.04,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.tertiary,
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
                      color: AppColors.onTertiary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.letter,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Estadísticas de ronda: timer (avisa en rojo al bajar), ronda y
  /// categorías respondidas.
  Widget _buildStats(BuildContext context, BastaState state, bool low) {
    final roundLabel = context.l10n
        .bastaRoundLabel(state.currentRound, state.totalRounds)
        .toUpperCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: NeoBox(
            color: AppColors.surfaceContainer,
            offset: 4,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.bastaGameTimer.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${state.timeLeft}s',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: low ? AppColors.error : AppColors.primaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: NeoBox(
            color: AppColors.surfaceContainer,
            offset: 4,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              roundLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: AppColors.tertiary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}