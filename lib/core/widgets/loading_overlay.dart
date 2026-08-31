import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Superpone un velo semitransparente + spinner encima de [child] mientras
/// [loading] es `true`, bloqueando la interacción con la pantalla de abajo.
///
/// Pensado para acciones que llaman a la nube (guardar nombre, elegir/comprar
/// avatar...): sin esto, con conexión mala el usuario toca el botón, no ve
/// ningún cambio y no sabe si su toque se registró.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.loading,
    required this.child,
  });

  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (loading)
          Positioned.fill(
            child: AbsorbPointer(
              child: Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryContainer,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
