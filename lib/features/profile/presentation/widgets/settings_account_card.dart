import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';

/// Tarjeta de cuenta: los dos botones que ya existían (cerrar sesión y
/// eliminar cuenta).
///
/// El mockup los muestra como bloque oscuro con botón gris-rojizo y botón
/// rojo sólido; aquí se mapean a [NeoButton] con esos mismos tonos.
/// No se añaden badges (`PELIGRO`) ni chevrons: no existen en la pantalla.
class SettingsAccountCard extends StatelessWidget {
  const SettingsAccountCard({
    super.key,
    required this.signOutLabel,
    required this.deleteLabel,
    required this.deleteEnabled,
    required this.onSignOut,
    required this.onDelete,
  });

  final String signOutLabel;
  final String deleteLabel;
  final bool deleteEnabled;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surfaceContainerLow,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          NeoButton(
            label: signOutLabel,
            icon: Icons.logout,
            expand: true,
            backgroundColor: AppColors.surfaceContainerHigh,
            foregroundColor: AppColors.dangerLight,
            onPressed: onSignOut,
          ),
          const SizedBox(height: 12),
          NeoButton(
            label: deleteLabel,
            icon: Icons.delete_forever_outlined,
            expand: true,
            danger: true,
            onPressed: deleteEnabled ? onDelete : null,
          ),
        ],
      ),
    );
  }
}
