import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';

/// Tarjeta de la tabla de corrección (mockup "word_review_compact"): palabra
/// de un jugador con nombre, contador de vetos "X/Y" y acción de veto (−).
///
/// La tarjeta del propio jugador ([isMe]) se resalta con borde y sombra cian;
/// las del rival llevan borde y sombra negra. Cuando el número de vetos de la
/// palabra supera el umbral (`vetos * 2 > jugadores`) se superpone el sello
/// "RECHAZADA" y la palabra se tacha en coral.
class CorrectionRow extends StatelessWidget {
  const CorrectionRow({
    super.key,
    required this.playerName,
    required this.word,
    required this.isMe,
    required this.vetoed,
    this.onVeto,
    this.vetoCount = 0,
    this.playerCount = 0,
  });

  final String playerName;

  /// Palabra escrita (o el marcador de vacío, p. ej. "—").
  final String word;

  /// `true` si esta fila corresponde al jugador actual (se resalta; también
  /// puede vetar su propia palabra).
  final bool isMe;

  /// `true` si el jugador actual ya vetó esta palabra (visual de "vetado").
  final bool vetoed;

  /// Acción al pulsar el icono −; `null` oculta el icono.
  final VoidCallback? onVeto;

  /// Nº de jugadores que han vetado esta palabra (para el contador "X/Y").
  final int vetoCount;

  /// Total de jugadores de la partida (denominador del contador).
  final int playerCount;

  bool get _rejected => vetoCount * 2 > playerCount;

  @override
  Widget build(BuildContext context) {
    final empty = word == '—';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isMe ? AppColors.surface : AppColors.surface,
            border: Border.all(
              color: isMe ? AppColors.primary : AppColors.stroke,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: isMe
                    ? AppColors.primaryContainer
                    : AppColors.shadow,
                offset: const Offset(4, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isMe ? context.l10n.bastaYouLabel : playerName.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isMe ? AppColors.primary : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _rejected ? AppColors.errorContainer : AppColors.tertiary,
                      border: Border.all(color: AppColors.stroke, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          offset: Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.thumb_down,
                          size: 12,
                          color: AppColors.stroke,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$vetoCount/$playerCount',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _rejected
                                ? AppColors.onErrorContainer
                                : AppColors.onTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        word,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: empty
                              ? AppColors.outline
                              : (_rejected
                                  ? AppColors.error
                                  : AppColors.onSurface),
                          decoration:
                              _rejected && !empty ? TextDecoration.lineThrough : null,
                          decorationColor: AppColors.errorContainer,
                          decorationThickness: 3,
                        ),
                      ),
                    ),
                  ),
                  if (onVeto != null) ...[
                    const SizedBox(width: 8),
                    _VetoButton(vetoed: vetoed, onVeto: onVeto!),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (_rejected && !empty)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Transform.rotate(
                  angle: -0.18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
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
                      context.l10n.bastaCorrectionRejected.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: AppColors.onError,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Botón − de veto: chapa negra/coral que se presiona como un sello.
class _VetoButton extends StatefulWidget {
  const _VetoButton({required this.vetoed, required this.onVeto});

  final bool vetoed;
  final VoidCallback onVeto;

  @override
  State<_VetoButton> createState() => _VetoButtonState();
}

class _VetoButtonState extends State<_VetoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onVeto,
      child: Container(
        width: 34,
        height: 34,
        margin: EdgeInsets.only(
          right: widget.vetoed ? 4 : 0,
          bottom: widget.vetoed ? 4 : 0,
        ),
        transform: Matrix4.translationValues(
          _pressed ? 4 : 0,
          _pressed ? 4 : 0,
          0,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.vetoed
              ? AppColors.errorContainer
              : AppColors.surfaceBright,
          border: Border.all(color: AppColors.stroke, width: 2),
          boxShadow: [
            if (!_pressed)
              const BoxShadow(
                color: AppColors.shadow,
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
          ],
        ),
        child: Icon(
          widget.vetoed ? Icons.remove_circle : Icons.close,
          size: 20,
          color: widget.vetoed
              ? AppColors.error
              : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}