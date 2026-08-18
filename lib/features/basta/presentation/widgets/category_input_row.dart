import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../application/basta_controller.dart';

/// Fila de entrada de una categoría en la fase [BastaPhase.playing]
/// (mockup "categories"): etiqueta amarilla girada y solapada sobre el borde
/// superior + caja de entrada grande estilo cómic con sombra dura.
///
/// Cada fila mantiene su propio [TextEditingController] (sembrado una sola
/// vez desde [CategoryInputRow.initialValue]) y reporta cada cambio al
/// controlador vía [BastaController.submitAnswer], que solo lo acumula en
/// local (las respuestas se persisten al parar o al expirar el timer).
///
/// El estado (un [State] propio por categoría, keyed por `category`) preserva
/// el texto tecleado entre rebuilds del timer, aunque `state.answers` no
/// incluya todavía la palabra (p. ej. con espacios finales).
class CategoryInputRow extends ConsumerStatefulWidget {
  const CategoryInputRow({
    super.key,
    required this.category,
    this.initialValue = '',
  });

  final String category;

  /// Respuesta ya escrita en el estado del controlador al crear la fila.
  final String initialValue;

  @override
  ConsumerState<CategoryInputRow> createState() => _CategoryInputRowState();
}

class _CategoryInputRowState extends ConsumerState<CategoryInputRow> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initialValue);
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focused != _focus.hasFocus) {
        setState(() => _focused = _focus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String word) {
    ref
        .read(bastaControllerProvider.notifier)
        .submitAnswer(widget.category, word);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          NeoBox(
            color: AppColors.surface,
            offset: 4,
            borderColor: _focused
                ? AppColors.primaryContainer
                : AppColors.stroke,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              onChanged: _onChanged,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
              cursorColor: AppColors.primaryContainer,
              decoration: InputDecoration(
                hintText: context.l10n.bastaGameInputHint,
                hintStyle: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 16,
                  color: AppColors.outline,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
            ),
          ),
          // Etiqueta flotante girada (mockup: solapada sobre el borde).
          Positioned(
            left: 16,
            top: -14,
            child: Transform.rotate(
              angle: 0.03,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tertiary,
                    border: Border.all(color: AppColors.stroke, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        offset: Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    widget.category.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: AppColors.onTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}