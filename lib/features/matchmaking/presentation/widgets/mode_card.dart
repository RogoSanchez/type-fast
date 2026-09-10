import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/audio/neo_button_sound.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';

/// Tarjeta de modo (Sprint cian / Duelo coral) con hover "lift" brutalista.
class ModeCard extends StatefulWidget {
  const ModeCard({super.key, required this.mode});

  final GameMode mode;

  @override
  State<ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<ModeCard> {
  bool _pressed = false;

  GameMode get mode => widget.mode;

  bool get _isDuel => mode == GameMode.duel;
  bool get _isBasta => mode == GameMode.basta;

  Color get _accent => _isDuel
      ? AppColors.error
      : (_isBasta ? AppColors.tertiary : AppColors.primary);

  Color get _boxColor => _isDuel
      ? AppColors.errorContainer
      : (_isBasta ? AppColors.tertiaryContainer : AppColors.primaryContainer);

  Color get _boxText => _isDuel
      ? AppColors.onErrorContainer
      : (_isBasta
            ? AppColors.onTertiaryContainer
            : AppColors.onPrimaryContainer);

  String _title(BuildContext context) => switch (mode) {
    GameMode.duel => context.l10n.matchmakingHomeModeDuelTitle,
    GameMode.basta => context.l10n.matchmakingHomeModeBastaTitle,
    GameMode.sprint => context.l10n.matchmakingHomeModeSprintTitle,
  };

  String _description(BuildContext context) => switch (mode) {
    GameMode.duel => context.l10n.matchmakingHomeModeDuelDescription,
    GameMode.basta => context.l10n.matchmakingHomeModeBastaDescription,
    GameMode.sprint => context.l10n.matchmakingHomeModeSprintDescription,
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        NeoButtonSound.play();
        context.push('/room-entry', extra: mode);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(
          _pressed ? 4 : 0,
          _pressed ? 4 : 0,
          0,
        ),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.stroke, width: 4),
          boxShadow: [
            if (!_pressed)
              BoxShadow(
                color: AppColors.shadow,
                offset: Offset(_pressed ? 0 : 6, _pressed ? 0 : 6),
                blurRadius: 0,
              ),
          ],
        ),
        child: Row(
          children: [
            NeoBox(
              width: 80,
              height: 80,
              color: _boxColor,
              offset: 4,
              alignment: Alignment.center,
              child: Icon(
                _isDuel
                    ? Icons.sports_kabaddi
                    : (_isBasta ? Icons.category_outlined : Icons.timer),
                size: 40,
                color: _boxText,
              ),
            ),
            const SizedBox(width: 16),

            // Expanded: la columna ocupa el resto del ancho de la Row y el
            // texto de la descripción puede envolver en varias líneas sin
            // desbordar el card (RenderFlex overflow horizontal).
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(context).toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _accent,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tag del modo (DUELO/SPRINT/CLASSIC) con sombra brutalista.
                  NeoBox(
                    color: _isDuel
                        ? AppColors.error
                        : _isBasta
                        ? AppColors.tertiary
                        : AppColors.primary,
                    offset: 2,
                    padding: const EdgeInsets.fromLTRB(6, 3, 6, 3),
                    child: Text(_isDuel
                        ? "${context.l10n.matchmakingHomeModeDuelTag} "
                        : (!_isBasta
                            ? context.l10n.roomEntryModeSprintTitle
                            : "Classic"),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Descripción del modo: varias líneas, alineada a la izquierda
                  // para que el texto largo no quede centrado y abarque bien.
                  Text(
                    _description(context),
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
