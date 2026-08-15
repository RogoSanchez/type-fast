import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Dialog de error reutilizable para toda la app.
///
/// Muestra un mensaje de error con icono, título opcional y un botón para
/// cerrar. Estilizado con el sistema brutalista (Overdrive Mono): borde
/// negro puro, esquinas rectas y acento coral.
///
/// Uso:
/// ```dart
/// await showAppErrorDialog(
///   context,
///   message: 'Las contraseñas no coinciden.',
///   title: 'No se pudo crear la cuenta',
/// );
/// ```
Future<void> showAppErrorDialog(
  BuildContext context, {
  required String message,
  String? title,
  String actionLabel = 'Entendido',
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.stroke, width: 4),
      ),
      icon: const Icon(
        Icons.error_outline,
        color: AppColors.error,
        size: 40,
      ),
      title: title == null
          ? null
          : Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurfaceVariant,
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.errorContainer,
            foregroundColor: AppColors.onErrorContainer,
            shape: const RoundedRectangleBorder(
              side: BorderSide(color: AppColors.stroke, width: 4),
            ),
          ),
          child: Text(actionLabel),
        ),
      ],
    ),
  );
}
