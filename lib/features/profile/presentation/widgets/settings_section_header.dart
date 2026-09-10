import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Cabecera de sección brutalista: icono + título en mono mayúsculas.
///
/// Replica el patrón del mockup (`PERFIL // NOMBRE VISIBLE`,
/// `AUDIO & FEEDBACK`…): texto de 12px, tracking ancho y acento cian
/// (rojo para la zona de cuenta). Solo da estilo a títulos que ya
/// existen en la pantalla; no añade contenido nuevo.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.accent = AppColors.primaryContainer,
  });

  final String title;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: accent),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }
}
